import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:huddle_server/src/business/email_verify.dart';
import 'package:huddle_server/src/business/party_rules.dart';
import 'package:huddle_server/src/business/place_search.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

Party _party({
  PartyStatus status = PartyStatus.open,
  bool openAtMeet = false,
}) => Party(
  leaderId: 1,
  placeId: 1,
  areaId: 1,
  dropLat: 17.4587,
  dropLng: 78.3639,
  vehicle: VehicleType.auto,
  seats: 3,
  joinMode: JoinMode.instant,
  womenOnly: false,
  showExactDrop: false,
  leavesAt: DateTime.utc(2026),
  status: status,
  openAtMeet: openAtMeet,
  quotedFare: 150,
);

void main() {
  group('isJoinable', () {
    test('open and going-with-openAtMeet are joinable', () {
      expect(isJoinable(_party(status: PartyStatus.open)), isTrue);
      expect(
        isJoinable(_party(status: PartyStatus.going, openAtMeet: true)),
        isTrue,
      );
      expect(
        isJoinable(_party(status: PartyStatus.going, openAtMeet: false)),
        isFalse,
      );
      expect(isJoinable(_party(status: PartyStatus.full)), isFalse);
      expect(isJoinable(_party(status: PartyStatus.riding)), isFalse);
      expect(isJoinable(_party(status: PartyStatus.done)), isFalse);
      expect(isJoinable(_party(status: PartyStatus.cancelled)), isFalse);
    });
  });

  group('email verification helpers', () {
    test('accepts college and work domains and normalises case/space', () {
      expect(normaliseWorkEmail('  Sana@IIIT.AC.IN  '), 'sana@iiit.ac.in');
      expect(normaliseWorkEmail('ravi@example.edu'), 'ravi@example.edu');
      expect(normaliseWorkEmail('me@company.edu.in'), 'me@company.edu.in');
      expect(normaliseWorkEmail('dev@acme-corp.com'), 'dev@acme-corp.com');
    });

    test('refuses free consumer providers', () {
      for (final email in [
        'a@gmail.com',
        'a@yahoo.co.in',
        'a@outlook.com',
        'a@hotmail.com',
        'a@live.com',
        'a@icloud.com',
        'a@proton.me',
        'a@rediffmail.com',
      ]) {
        expect(
          () => normaliseWorkEmail(email),
          throwsA(
            isA<HuddleException>().having(
              (e) => e.message,
              'message',
              'Use your college or work email.',
            ),
          ),
        );
      }
    });

    test('generates 6-digit codes and hashes consistently', () {
      final code = generateEmailCode();
      expect(code, matches(RegExp(r'^\d{6}$')));
      final h1 = hashEmailCode(
        secret: 's',
        email: 'a@iiit.ac.in',
        code: '123456',
      );
      final h2 = hashEmailCode(
        secret: 's',
        email: 'a@iiit.ac.in',
        code: '123456',
      );
      final h3 = hashEmailCode(
        secret: 's',
        email: 'b@iiit.ac.in',
        code: '123456',
      );
      expect(hashesEqual(h1, h2), isTrue);
      expect(hashesEqual(h1, h3), isFalse);
    });
  });

  group('PlaceSearch', () {
    final areas = [
      Area(
        name: 'Charminar',
        locality: 'Old City',
        lat: 17.3616,
        lng: 78.4747,
      ),
    ];

    setUp(PlaceSearch.resetForTest);

    test('parses Photon GeoJSON, drops out-of-area and duplicates', () {
      final decoded = {
        'features': [
          {
            'geometry': {
              'coordinates': [78.4747, 17.3616],
            },
            'properties': {
              'name': 'Charminar',
              'district': 'Old City',
              'city': 'Hyderabad',
            },
          },
          // Duplicate within 80 m.
          {
            'geometry': {
              'coordinates': [78.4748, 17.3617],
            },
            'properties': {
              'name': 'Charminar',
              'district': 'Old City',
              'city': 'Hyderabad',
            },
          },
          // Far outside coverage area.
          {
            'geometry': {
              'coordinates': [72.8777, 19.0760],
            },
            'properties': {
              'name': 'Mumbai Place',
              'city': 'Mumbai',
            },
          },
        ],
      };
      final results = PlaceSearch.parsePhoton(decoded, areas);
      expect(results, hasLength(1));
      expect(results.first.name, 'Charminar');
      expect(results.first.area, 'Old City, Hyderabad');
      expect(results.first.lat, closeTo(17.3616, 0.0001));
      expect(results.first.lng, closeTo(78.4747, 0.0001));
    });

    // Copied from real replies for these searches.
    Map<String, Object> place(
      String name,
      String key,
      String district,
      double lng,
      double lat,
    ) => {
      'geometry': {
        'coordinates': [lng, lat],
      },
      'properties': {
        'name': name,
        'osm_key': key,
        if (district.isNotEmpty) 'district': district,
        if (key == 'railway') 'city': 'Hyderabad',
        'state': 'Telangana',
      },
    };

    test('keeps courts and junctions, drops administrative areas', () {
      final results = PlaceSearch.parsePhoton({
        'features': [
          place(
            'District Court Buildings Complex',
            'amenity',
            'Ward 20 RK Puram',
            78.547541,
            17.35368,
          ),
          place(
            'Charminar Circle',
            'highway',
            'Ward 49 Ghansi Bazar',
            78.4743529,
            17.3616161,
          ),
          place('Charminar mandal', 'boundary', '', 78.4872143, 17.3621963),
          place('Old City South', 'boundary', '', 78.4872143, 17.3621963),
          place('Ward 12', 'place', '', 78.4872143, 17.3621963),
        ],
      }, areas);
      expect(
        [for (final r in results) r.name],
        ['District Court Buildings Complex', 'Charminar Circle'],
      );
      expect(results.first.area, 'RK Puram');
    });

    test('shows one of two rows that would read the same', () {
      const here = 'Ward 122 Vivekananda Nagar Colony';
      final results = PlaceSearch.parsePhoton({
        'features': [
          place('Kukatpally', 'place', here, 78.4054408, 17.4930841),
          place('Kukatpally', 'railway', here, 78.411638, 17.4850883),
          place(
            'Kukatpally',
            'railway',
            'Ward 121 Kukatpally Housing',
            78.411303,
            17.485523,
          ),
        ],
      }, const []);
      expect(
        [for (final r in results) r.area],
        [
          'Vivekananda Nagar Colony',
          'Kukatpally Housing, Hyderabad',
        ],
      );
    });

    test('returns empty for queries shorter than 3 chars', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      });
      final search = PlaceSearch(client: client);
      expect(await search.search('ch', areas), isEmpty);
      expect(calls, 0);
    });

    test('caches results for 24 hours by normalised query', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response(
          jsonEncode({
            'features': [
              {
                'geometry': {
                  'coordinates': [78.4747, 17.3616],
                },
                'properties': {'name': 'Charminar', 'city': 'Hyderabad'},
              },
            ],
          }),
          200,
        );
      });
      final search = PlaceSearch(client: client);
      final first = await search.search('  Charminar ', areas);
      final second = await search.search('charminar', areas);
      expect(first, hasLength(1));
      expect(second, hasLength(1));
      expect(calls, 1);
    });

    test('propagates timeout errors', () async {
      final client = MockClient((_) async {
        throw TimeoutException('timed out');
      });
      final search = PlaceSearch(client: client);
      expect(
        () => search.search('Charminar', areas),
        throwsA(isA<TimeoutException>()),
      );
    });

    test('strips Ward prefixes and drops mandal admin areas (D7)', () {
      final decoded = {
        'features': [
          {
            'geometry': {
              'coordinates': [78.4747, 17.3616],
            },
            'properties': {
              'name': 'Charminar mandal',
              'city': 'Hyderabad',
            },
          },
          {
            'geometry': {
              'coordinates': [78.4747, 17.3616],
            },
            'properties': {
              'name': 'Falaknuma Palace',
              'district': 'Ward 46 Falaknuma',
              'state': 'Telangana',
            },
          },
        ],
      };
      final results = PlaceSearch.parsePhoton(decoded, areas);
      expect(results, hasLength(1));
      expect(results.first.name, 'Falaknuma Palace');
      expect(results.first.area, 'Falaknuma');
    });
  });
}
