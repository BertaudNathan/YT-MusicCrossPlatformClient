import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/infrastructure/file_picker_saver.dart';

/// Fenêtre du système : retient ce qui lui est demandé, et répond [place].
final class _Dialog {
  new(this.place);

  final Uri? place;
  final asked = <Object?>[];

  Future<Uri?> open({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
  }) async {
    asked
      ..addAll([fileName, bytes, mimeType, dialogTitle])
      ..addAll([
        windowsOptions.lockParentWindow,
        linuxOptions.lockParentWindow,
      ]);
    return place;
  }
}

void main() {
  const file = ExportFile(
    name: 'history.csv',
    mimeType: 'text/csv',
    bytes: [1, 2],
  );

  test('should hand the file over to a dialog that holds the app', () async {
    final dialog = _Dialog(Uri.file('/tmp/history.csv'));

    final saved = await FilePickerSaver(open: dialog.open)
        .save(file, title: 'Export');

    expect(saved, isTrue);
    expect(dialog.asked, [
      ...['history.csv', file.bytes, 'text/csv', 'Export'],
      ...[true, true],
    ]);
  });

  test('should tell when the dialog is closed', () async {
    final saver = FilePickerSaver(open: _Dialog(null).open);

    expect(await saver.save(file, title: 'Export'), isFalse);
  });
}
