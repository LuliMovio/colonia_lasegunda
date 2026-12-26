// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

class PickedFile {
  final String name;
  final Uint8List bytes;
  final String mimeType;
  const PickedFile({required this.name, required this.bytes, required this.mimeType});
}

Future<PickedFile?> pickImageOrVideo() async {
  final input = html.FileUploadInputElement()
    ..accept = 'image/*,video/*'
    ..multiple = false;
  input.click();

  await input.onChange.first;
  final files = input.files;
  if (files == null || files.isEmpty) return null;
  final file = files.first;

  final reader = html.FileReader();
  final completer = Completer<PickedFile?>();
  reader.onLoad.listen((_) {
    final result = reader.result;
    if (result is ByteBuffer) {
      completer.complete(PickedFile(
        name: file.name,
        bytes: result.asUint8List(),
        mimeType: file.type,
      ));
    } else if (result is Uint8List) {
      completer.complete(PickedFile(name: file.name, bytes: result, mimeType: file.type));
    } else {
      completer.complete(null);
    }
  });
  reader.onError.listen((_) => completer.complete(null));
  reader.readAsArrayBuffer(file);
  return completer.future;
}
