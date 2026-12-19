import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';

/// Whether someone is signed in on this phone.
final signedInProvider = NotifierProvider<SignedIn, bool>(SignedIn.new);

class SignedIn extends Notifier<bool> {
  @override
  bool build() {
    void update() => state = client.auth.isAuthenticated;
    client.auth.authInfoListenable.addListener(update);
    ref.onDispose(() => client.auth.authInfoListenable.removeListener(update));
    return client.auth.isAuthenticated;
  }
}

/// The signed-in user's own profile.
final profileProvider = AsyncNotifierProvider<ProfileNotifier, MyProfile>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<MyProfile> {
  @override
  Future<MyProfile> build() {
    ref.watch(signedInProvider);
    return client.profile.get();
  }

  void set(MyProfile profile) => state = AsyncData(profile);
}

final blockedProvider = FutureProvider.autoDispose<List<BlockedPerson>>(
  (ref) => client.safety.blocked(),
);
