import 'dart:js_interop';

// Written in web/torch.js, which index.html loads.
@JS('huddleTorch')
external _Torch? get _torch;

extension type _Torch._(JSObject _) implements JSObject {
  external bool maybe();
  external JSPromise<JSString> start();
  external void set(bool on);
  external void stop();
}

bool webTorchMaybe() => _torch?.maybe() ?? false;

Future<String> webTorchStart() async =>
    (await _torch?.start().toDart)?.toDart ?? 'none';

void webTorchSet(bool on) => _torch?.set(on);

void webTorchStop() => _torch?.stop();
