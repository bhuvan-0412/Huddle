import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/place_search.dart';
import '../generated/protocol.dart';

/// Place search backed by Photon (OpenStreetMap), proxied through the server.
class SearchEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _search = PlaceSearch();

  Future<List<PlaceResult>> places(Session session, String query) async {
    final me = await requireProfile(session);
    final trimmed = PlaceSearch.normaliseQuery(query);
    if (trimmed.length < 3 || trimmed.length > 80) return [];
    if (!PlaceSearch.allowUser(me.id!, DateTime.now().toUtc())) {
      fail('Too many searches. Wait a moment and try again.');
    }
    final areas = await Area.db.find(session);
    try {
      return await _search.search(query, areas);
    } catch (_) {
      fail("Can't search more places right now. You can still move the map.");
    }
  }
}
