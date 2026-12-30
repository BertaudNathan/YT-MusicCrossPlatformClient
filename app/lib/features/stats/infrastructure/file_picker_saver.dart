import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';

/// Ouvre la fenêtre d'enregistrement du système ; rend `null` si elle est
/// fermée sans choisir.
typedef SaveDialog = Future<Uri?> Function({
  required String fileName,
  required Uint8List bytes,
  required String mimeType,
});

/// Enregistre là où l'utilisateur le choisit, avec `file_picker` (ADR 0037) :
/// seul code de l'app qui l'importe.
final class FilePickerSaver implements ExportFileSaver {
  const new({this._open = FilePicker.saveFile});

  final SaveDialog _open;

  @override
  Future<bool> save(ExportFile file) async {
    final place = await _open(
      fileName: file.name,
      bytes: Uint8List.fromList(file.bytes),
      mimeType: file.mimeType,
    );
    return place != null;
  }
}
