/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:typed_data' as _idt;
import 'package:huddle_server/src/generated/app_language.dart' as _i75hq9yn;
import 'package:huddle_server/src/generated/future_calls.dart' as _i8bs1mw3;
import 'package:huddle_server/src/generated/gender.dart' as _i7r9j00r;
import 'package:huddle_server/src/generated/join_mode.dart' as _im7vvlju;
import 'package:huddle_server/src/generated/phrase_key.dart' as _iyug6zr9;
import 'package:huddle_server/src/generated/report_reason.dart' as _isi1rgqn;
import 'package:huddle_server/src/generated/rider.dart' as _i10vmwr4;
import 'package:huddle_server/src/generated/vehicle.dart' as _iveo10t4;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/chat_endpoint.dart' as _ihc7hrsa;
import '../endpoints/group_endpoint.dart' as _iknqvl2r;
import '../endpoints/live_endpoint.dart' as _ixgr9pqx;
import '../endpoints/party_endpoint.dart' as _itnph8yg;
import '../endpoints/phone_auth_endpoint.dart' as _i7evazj0;
import '../endpoints/profile_endpoint.dart' as _i2cx2pww;
import '../endpoints/ride_endpoint.dart' as _irslfrr6;
import '../endpoints/safety_endpoint.dart' as _ipwa84iq;
import '../endpoints/search_endpoint.dart' as _ipmmezh5;
import '../endpoints/voice_endpoint.dart' as _iq0gswfc;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'chat': _ihc7hrsa.ChatEndpoint()
        ..initialize(
          server,
          'chat',
          null,
        ),
      'group': _iknqvl2r.GroupEndpoint()
        ..initialize(
          server,
          'group',
          null,
        ),
      'live': _ixgr9pqx.LiveEndpoint()
        ..initialize(
          server,
          'live',
          null,
        ),
      'party': _itnph8yg.PartyEndpoint()
        ..initialize(
          server,
          'party',
          null,
        ),
      'phoneAuth': _i7evazj0.PhoneAuthEndpoint()
        ..initialize(
          server,
          'phoneAuth',
          null,
        ),
      'profile': _i2cx2pww.ProfileEndpoint()
        ..initialize(
          server,
          'profile',
          null,
        ),
      'ride': _irslfrr6.RideEndpoint()
        ..initialize(
          server,
          'ride',
          null,
        ),
      'safety': _ipwa84iq.SafetyEndpoint()
        ..initialize(
          server,
          'safety',
          null,
        ),
      'search': _ipmmezh5.SearchEndpoint()
        ..initialize(
          server,
          'search',
          null,
        ),
      'voice': _iq0gswfc.VoiceEndpoint()
        ..initialize(
          server,
          'voice',
          null,
        ),
    };
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['chat'] = _is.EndpointConnector(
      name: 'chat',
      endpoint: endpoints['chat']!,
      methodConnectors: {
        'send': _is.MethodConnector(
          name: 'send',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _ihc7hrsa.ChatEndpoint).send(
                session,
                params['partyId'],
                params['text'],
              ),
        ),
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _ihc7hrsa.ChatEndpoint).list(
                session,
                params['partyId'],
              ),
        ),
        'quickReplies': _is.MethodConnector(
          name: 'quickReplies',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _ihc7hrsa.ChatEndpoint)
                  .quickReplies(session),
        ),
      },
    );
    connectors['group'] = _is.EndpointConnector(
      name: 'group',
      endpoint: endpoints['group']!,
      methodConnectors: {
        'mine': _is.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['group'] as _iknqvl2r.GroupEndpoint).mine(session),
        ),
        'setGoing': _is.MethodConnector(
          name: 'setGoing',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['group'] as _iknqvl2r.GroupEndpoint).setGoing(
                    session,
                    params['placeId'],
                    params['lat'],
                    params['lng'],
                  ),
        ),
        'notGoing': _is.MethodConnector(
          name: 'notGoing',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['group'] as _iknqvl2r.GroupEndpoint).notGoing(
                    session,
                    params['placeId'],
                  ),
        ),
        'going': _is.MethodConnector(
          name: 'going',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riding': _is.ParameterDescription(
              name: 'riding',
              type: _is.getType<_i7r9j00r.Gender?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['group'] as _iknqvl2r.GroupEndpoint).going(
                session,
                params['placeId'],
                riding: params['riding'],
              ),
        ),
        'impact': _is.MethodConnector(
          name: 'impact',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['group'] as _iknqvl2r.GroupEndpoint).impact(
                session,
                params['placeId'],
              ),
        ),
      },
    );
    connectors['live'] = _is.EndpointConnector(
      name: 'live',
      endpoint: endpoints['live']!,
      methodConnectors: {
        'place': _is.MethodStreamConnector(
          name: 'place',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riding': _is.ParameterDescription(
              name: 'riding',
              type: _is.getType<_i7r9j00r.Gender?>(),
              nullable: true,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).place(
                session,
                params['placeId'],
                riding: params['riding'],
              ),
        ),
        'party': _is.MethodStreamConnector(
          name: 'party',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).party(
                session,
                params['partyId'],
              ),
        ),
      },
    );
    connectors['party'] = _is.EndpointConnector(
      name: 'party',
      endpoint: endpoints['party']!,
      methodConnectors: {
        'place': _is.MethodConnector(
          name: 'place',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).place(
                session,
                params['placeId'],
              ),
        ),
        'placeByCode': _is.MethodConnector(
          name: 'placeByCode',
          params: {
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).placeByCode(
                    session,
                    params['code'],
                  ),
        ),
        'appAddress': _is.MethodConnector(
          name: 'appAddress',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint)
                  .appAddress(session),
        ),
        'pickupAt': _is.MethodConnector(
          name: 'pickupAt',
          params: {
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).pickupAt(
                    session,
                    params['lat'],
                    params['lng'],
                  ),
        ),
        'createGroup': _is.MethodConnector(
          name: 'createGroup',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).createGroup(
                    session,
                    name: params['name'],
                    lat: params['lat'],
                    lng: params['lng'],
                  ),
        ),
        'areas': _is.MethodConnector(
          name: 'areas',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).areas(
                session,
              ),
        ),
        'board': _is.MethodConnector(
          name: 'board',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riding': _is.ParameterDescription(
              name: 'riding',
              type: _is.getType<_i7r9j00r.Gender?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).board(
                session,
                params['placeId'],
                riding: params['riding'],
              ),
        ),
        'suggestedRadius': _is.MethodConnector(
          name: 'suggestedRadius',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint)
                  .suggestedRadius(session),
        ),
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'dropLat': _is.ParameterDescription(
              name: 'dropLat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'dropLng': _is.ParameterDescription(
              name: 'dropLng',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'vehicle': _is.ParameterDescription(
              name: 'vehicle',
              type: _is.getType<_iveo10t4.VehicleType>(),
              nullable: false,
            ),
            'joinMode': _is.ParameterDescription(
              name: 'joinMode',
              type: _is.getType<_im7vvlju.JoinMode>(),
              nullable: false,
            ),
            'womenOnly': _is.ParameterDescription(
              name: 'womenOnly',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'showExactDrop': _is.ParameterDescription(
              name: 'showExactDrop',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'leavesInMinutes': _is.ParameterDescription(
              name: 'leavesInMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'etaMinutes': _is.ParameterDescription(
              name: 'etaMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'quotedFare': _is.ParameterDescription(
              name: 'quotedFare',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'rider': _is.ParameterDescription(
              name: 'rider',
              type: _is.getType<_i10vmwr4.Rider?>(),
              nullable: true,
            ),
            'practice': _is.ParameterDescription(
              name: 'practice',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).create(
                session,
                placeId: params['placeId'],
                dropLat: params['dropLat'],
                dropLng: params['dropLng'],
                vehicle: params['vehicle'],
                joinMode: params['joinMode'],
                womenOnly: params['womenOnly'],
                showExactDrop: params['showExactDrop'],
                leavesInMinutes: params['leavesInMinutes'],
                etaMinutes: params['etaMinutes'],
                quotedFare: params['quotedFare'],
                rider: params['rider'],
                practice: params['practice'],
              ),
        ),
        'search': _is.MethodConnector(
          name: 'search',
          params: {
            'placeId': _is.ParameterDescription(
              name: 'placeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'destLat': _is.ParameterDescription(
              name: 'destLat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'destLng': _is.ParameterDescription(
              name: 'destLng',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'radiusM': _is.ParameterDescription(
              name: 'radiusM',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'etaMinutes': _is.ParameterDescription(
              name: 'etaMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riding': _is.ParameterDescription(
              name: 'riding',
              type: _is.getType<_i7r9j00r.Gender?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).search(
                session,
                placeId: params['placeId'],
                destLat: params['destLat'],
                destLng: params['destLng'],
                radiusM: params['radiusM'],
                etaMinutes: params['etaMinutes'],
                riding: params['riding'],
              ),
        ),
        'join': _is.MethodConnector(
          name: 'join',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'etaMinutes': _is.ParameterDescription(
              name: 'etaMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'destLat': _is.ParameterDescription(
              name: 'destLat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'destLng': _is.ParameterDescription(
              name: 'destLng',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'radiusM': _is.ParameterDescription(
              name: 'radiusM',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'rider': _is.ParameterDescription(
              name: 'rider',
              type: _is.getType<_i10vmwr4.Rider?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).join(
                session,
                params['partyId'],
                etaMinutes: params['etaMinutes'],
                destLat: params['destLat'],
                destLng: params['destLng'],
                radiusM: params['radiusM'],
                rider: params['rider'],
              ),
        ),
        'approve': _is.MethodConnector(
          name: 'approve',
          params: {
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).approve(
                    session,
                    params['memberId'],
                  ),
        ),
        'decline': _is.MethodConnector(
          name: 'decline',
          params: {
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).decline(
                    session,
                    params['memberId'],
                  ),
        ),
        'leave': _is.MethodConnector(
          name: 'leave',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).leave(
                session,
                params['partyId'],
              ),
        ),
        'wait': _is.MethodConnector(
          name: 'wait',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'minutes': _is.ParameterDescription(
              name: 'minutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).wait(
                session,
                params['partyId'],
                params['minutes'],
              ),
        ),
        'updateEta': _is.MethodConnector(
          name: 'updateEta',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'etaMinutes': _is.ParameterDescription(
              name: 'etaMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).updateEta(
                    session,
                    params['partyId'],
                    params['etaMinutes'],
                  ),
        ),
        'updateFare': _is.MethodConnector(
          name: 'updateFare',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'quotedFare': _is.ParameterDescription(
              name: 'quotedFare',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).updateFare(
                    session,
                    params['partyId'],
                    params['quotedFare'],
                  ),
        ),
        'go': _is.MethodConnector(
          name: 'go',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).go(
                session,
                params['partyId'],
              ),
        ),
        'imHere': _is.MethodConnector(
          name: 'imHere',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).imHere(
                session,
                params['partyId'],
              ),
        ),
        'find': _is.MethodConnector(
          name: 'find',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).find(
                session,
                params['partyId'],
                params['memberId'],
              ),
        ),
        'leaveBehind': _is.MethodConnector(
          name: 'leaveBehind',
          params: {
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).leaveBehind(
                    session,
                    params['memberId'],
                  ),
        ),
        'foundRide': _is.MethodConnector(
          name: 'foundRide',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'plate': _is.ParameterDescription(
              name: 'plate',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).foundRide(
                    session,
                    params['partyId'],
                    params['plate'],
                  ),
        ),
        'startRide': _is.MethodConnector(
          name: 'startRide',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).startRide(
                    session,
                    params['partyId'],
                  ),
        ),
        'finish': _is.MethodConnector(
          name: 'finish',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).finish(
                session,
                params['partyId'],
              ),
        ),
        'markUnpaid': _is.MethodConnector(
          name: 'markUnpaid',
          params: {
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'unpaid': _is.ParameterDescription(
              name: 'unpaid',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).markUnpaid(
                    session,
                    params['memberId'],
                    params['unpaid'],
                  ),
        ),
        'reached': _is.MethodConnector(
          name: 'reached',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).reached(
                    session,
                    params['partyId'],
                  ),
        ),
        'get': _is.MethodConnector(
          name: 'get',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint).get(
                session,
                params['partyId'],
              ),
        ),
        'current': _is.MethodConnector(
          name: 'current',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['party'] as _itnph8yg.PartyEndpoint)
                  .current(session),
        ),
        'dismiss': _is.MethodConnector(
          name: 'dismiss',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).dismiss(
                    session,
                    params['partyId'],
                  ),
        ),
        'tripLink': _is.MethodConnector(
          name: 'tripLink',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['party'] as _itnph8yg.PartyEndpoint).tripLink(
                    session,
                    params['partyId'],
                  ),
        ),
      },
    );
    connectors['phoneAuth'] = _is.EndpointConnector(
      name: 'phoneAuth',
      endpoint: endpoints['phoneAuth']!,
      methodConnectors: {
        'requestCode': _is.MethodConnector(
          name: 'requestCode',
          params: {
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['phoneAuth'] as _i7evazj0.PhoneAuthEndpoint)
                  .requestCode(
                    session,
                    params['phone'],
                  ),
        ),
        'verifyCode': _is.MethodConnector(
          name: 'verifyCode',
          params: {
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['phoneAuth'] as _i7evazj0.PhoneAuthEndpoint)
                  .verifyCode(
                    session,
                    params['phone'],
                    params['code'],
                  ),
        ),
      },
    );
    connectors['profile'] = _is.EndpointConnector(
      name: 'profile',
      endpoint: endpoints['profile']!,
      methodConnectors: {
        'get': _is.MethodConnector(
          name: 'get',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .get(session),
        ),
        'preview': _is.MethodConnector(
          name: 'preview',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .preview(session),
        ),
        'save': _is.MethodConnector(
          name: 'save',
          params: {
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'showUsername': _is.ParameterDescription(
              name: 'showUsername',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'gender': _is.ParameterDescription(
              name: 'gender',
              type: _is.getType<_i7r9j00r.Gender>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<_i75hq9yn.AppLanguage>(),
              nullable: false,
            ),
            'emergencyContact': _is.ParameterDescription(
              name: 'emergencyContact',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['profile'] as _i2cx2pww.ProfileEndpoint).save(
                    session,
                    displayName: params['displayName'],
                    showUsername: params['showUsername'],
                    gender: params['gender'],
                    language: params['language'],
                    emergencyContact: params['emergencyContact'],
                  ),
        ),
        'updateDetails': _is.MethodConnector(
          name: 'updateDetails',
          params: {
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'gender': _is.ParameterDescription(
              name: 'gender',
              type: _is.getType<_i7r9j00r.Gender?>(),
              nullable: true,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<_i75hq9yn.AppLanguage?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .updateDetails(
                    session,
                    displayName: params['displayName'],
                    gender: params['gender'],
                    language: params['language'],
                  ),
        ),
        'updateShownName': _is.MethodConnector(
          name: 'updateShownName',
          params: {
            'showUsername': _is.ParameterDescription(
              name: 'showUsername',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .updateShownName(
                    session,
                    showUsername: params['showUsername'],
                    displayName: params['displayName'],
                  ),
        ),
        'updateEmergencyContact': _is.MethodConnector(
          name: 'updateEmergencyContact',
          params: {
            'emergencyContact': _is.ParameterDescription(
              name: 'emergencyContact',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .updateEmergencyContact(
                    session,
                    emergencyContact: params['emergencyContact'],
                  ),
        ),
        'newNickname': _is.MethodConnector(
          name: 'newNickname',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .newNickname(session),
        ),
        'requestEmailCode': _is.MethodConnector(
          name: 'requestEmailCode',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .requestEmailCode(
                    session,
                    params['email'],
                  ),
        ),
        'verifyEmailCode': _is.MethodConnector(
          name: 'verifyEmailCode',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .verifyEmailCode(
                    session,
                    params['email'],
                    params['code'],
                  ),
        ),
        'removeEmail': _is.MethodConnector(
          name: 'removeEmail',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i2cx2pww.ProfileEndpoint)
                  .removeEmail(session),
        ),
      },
    );
    connectors['ride'] = _is.EndpointConnector(
      name: 'ride',
      endpoint: endpoints['ride']!,
      methodConnectors: {
        'past': _is.MethodConnector(
          name: 'past',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).past(session),
        ),
        'summary': _is.MethodConnector(
          name: 'summary',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).summary(
                session,
                params['partyId'],
              ),
        ),
        'feedback': _is.MethodConnector(
          name: 'feedback',
          params: {
            'partyId': _is.ParameterDescription(
              name: 'partyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'again': _is.ParameterDescription(
              name: 'again',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).feedback(
                session,
                params['partyId'],
                params['again'],
              ),
        ),
      },
    );
    connectors['safety'] = _is.EndpointConnector(
      name: 'safety',
      endpoint: endpoints['safety']!,
      methodConnectors: {
        'block': _is.MethodConnector(
          name: 'block',
          params: {
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).block(
                    session,
                    params['memberId'],
                  ),
        ),
        'report': _is.MethodConnector(
          name: 'report',
          params: {
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<_isi1rgqn.ReportReason>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).report(
                    session,
                    params['memberId'],
                    params['reason'],
                    params['note'],
                  ),
        ),
        'blocked': _is.MethodConnector(
          name: 'blocked',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['safety'] as _ipwa84iq.SafetyEndpoint)
                  .blocked(session),
        ),
        'unblock': _is.MethodConnector(
          name: 'unblock',
          params: {
            'blockId': _is.ParameterDescription(
              name: 'blockId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).unblock(
                    session,
                    params['blockId'],
                  ),
        ),
      },
    );
    connectors['search'] = _is.EndpointConnector(
      name: 'search',
      endpoint: endpoints['search']!,
      methodConnectors: {
        'places': _is.MethodConnector(
          name: 'places',
          params: {
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['search'] as _ipmmezh5.SearchEndpoint).places(
                    session,
                    params['query'],
                  ),
        ),
      },
    );
    connectors['voice'] = _is.EndpointConnector(
      name: 'voice',
      endpoint: endpoints['voice']!,
      methodConnectors: {
        'canTranslate': _is.MethodConnector(
          name: 'canTranslate',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['voice'] as _iq0gswfc.VoiceEndpoint)
                  .canTranslate(session),
        ),
        'phrase': _is.MethodConnector(
          name: 'phrase',
          params: {
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<_iyug6zr9.PhraseKey>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<_i75hq9yn.AppLanguage>(),
              nullable: false,
            ),
            'areaId': _is.ParameterDescription(
              name: 'areaId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['voice'] as _iq0gswfc.VoiceEndpoint).phrase(
                session,
                params['key'],
                params['language'],
                areaId: params['areaId'],
              ),
        ),
        'translate': _is.MethodConnector(
          name: 'translate',
          params: {
            'audio': _is.ParameterDescription(
              name: 'audio',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
            'target': _is.ParameterDescription(
              name: 'target',
              type: _is.getType<_i75hq9yn.AppLanguage>(),
              nullable: false,
            ),
            'source': _is.ParameterDescription(
              name: 'source',
              type: _is.getType<_i75hq9yn.AppLanguage?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['voice'] as _iq0gswfc.VoiceEndpoint).translate(
                    session,
                    params['audio'],
                    params['target'],
                    source: params['source'],
                  ),
        ),
        'translateText': _is.MethodConnector(
          name: 'translateText',
          params: {
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'target': _is.ParameterDescription(
              name: 'target',
              type: _is.getType<_i75hq9yn.AppLanguage>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['voice'] as _iq0gswfc.VoiceEndpoint).translateText(
                    session,
                    params['text'],
                    params['target'],
                  ),
        ),
      },
    );
  }

  @override
  _is.FutureCallDispatch? get futureCalls {
    return _i8bs1mw3.FutureCalls();
  }
}
