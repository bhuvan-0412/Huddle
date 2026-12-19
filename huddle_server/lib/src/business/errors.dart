import '../generated/protocol.dart';

/// Stops the request with a message the app shows as is.
Never fail(String message) => throw HuddleException(message: message);
