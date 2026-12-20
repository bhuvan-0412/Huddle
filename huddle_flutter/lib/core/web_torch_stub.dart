/// Only browsers need this. Installed apps use the phone's own light.
bool webTorchMaybe() => false;
Future<String> webTorchStart() async => 'none';
void webTorchSet(bool on) {}
void webTorchStop() {}
