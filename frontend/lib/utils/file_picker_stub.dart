import 'dart:typed_data';

class PickedFile {
  final String name;
  final Uint8List bytes;
  final String mimeType;
  const PickedFile({required this.name, required this.bytes, required this.mimeType});
}

Future<PickedFile?> pickImageOrVideo() async {
  throw UnsupportedError('La carga de archivos solo está disponible en web en esta versión.');
}
