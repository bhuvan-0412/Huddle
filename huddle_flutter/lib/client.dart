import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'providers/live.dart';

// When you are running the app on a physical device, you need to set the
// server URL to the IP address of your computer. You can find the IP
// address by running `ipconfig` on Windows or `ifconfig` on Mac/Linux.
//
// You can set the variable when running or building your app like this:
// E.g. `flutter run --dart-define=SERVER_URL=https://api.example.com/`.
//
// Otherwise, the server URL is fetched from the assets/config.json file or
// defaults to http://$localhost:8080/ if not found.
final serverUrl = getServerUrl();

/// Sets up a global client object that can be used to talk to the server from
/// anywhere in our app. The client is generated from your server code
/// and is set up to connect to a Serverpod running on a local server on
/// the default port. You will need to modify this to connect to staging or
/// production servers.
/// In a larger app, you may want to use the dependency injection of your choice
/// instead of using a global client object. This is just a simple example.
late final Client client;

Future<void> initializeClient() async {
  var url = Uri.parse(await serverUrl);
  // Phones on the same Wi-Fi open the app by this computer's address, where
  // "localhost" would mean the phone itself.
  final host = Uri.base.host;
  if (kIsWeb && url.host == 'localhost' && host != 'localhost') {
    url = url.replace(host: host);
  }
  client = Client(url.toString())
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager(
      // Browsers only offer encrypted storage over HTTPS or on localhost. On a
      // plain Wi-Fi address, stay signed in until the page is closed instead.
      storage: kIsWeb && Uri.base.scheme == 'http' && host != 'localhost'
          ? _MemoryStorage()
          : null,
    );
  client.connectivityMonitor?.addListener(liveLink.network);
  unawaited(client.auth.initialize());
}

class _MemoryStorage implements ClientAuthSuccessStorage {
  AuthSuccess? _data;

  @override
  Future<AuthSuccess?> get() async => _data;

  @override
  Future<void> set(AuthSuccess? data) async => _data = data;
}
