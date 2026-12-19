import 'package:serverpod/serverpod.dart';

/// Lets the CDN keep the app's page and its config close to the phone, as it
/// already does for the scripts. Without this each of them waits for a trip to
/// the server on every start. Browsers still check for a newer copy each time,
/// and a deploy empties the CDN.
Middleware edgeCache() =>
    (next) => (request) async {
      final result = await next(request);
      if (result is! Response || !_shared.contains(request.url.path)) {
        return result;
      }
      if (result.statusCode != 200 && result.statusCode != 304) return result;
      return result.copyWith(
        headers: result.headers.transform(
          (h) => h.cacheControl = CacheControlHeader(
            publicCache: true,
            maxAge: 0,
            sMaxAge: const Duration(days: 1).inSeconds,
          ),
        ),
      );
    };

/// The same for everyone, so nothing personal is ever shared.
const _shared = {'/', '/assets/assets/config.json'};
