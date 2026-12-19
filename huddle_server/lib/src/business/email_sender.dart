import 'package:serverpod/serverpod.dart';

/// Interface for sending email verification codes.
/// Returns null from [of] when no email provider is configured, matching [Gnani].
abstract class EmailSender {
  Future<void> sendCode({
    required String to,
    required String code,
    required Duration expiresIn,
  });

  /// Returns a configured [EmailSender], or null if none is set up yet.
  static EmailSender? of(Session session) => null;
}
