// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:typed_data';

void descargar(Uint8List bytes, String nombre) {
  final url = html.Url.createObjectUrlFromBlob(html.Blob([bytes]));
  html.AnchorElement(href: url)
    ..download = nombre
    ..click();
  html.Url.revokeObjectUrl(url);
}
