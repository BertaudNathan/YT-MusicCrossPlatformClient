import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/infrastructure/file_picker_saver.dart';

void main() {
  const file = ExportFile(
    name: 'history.csv',
    mimeType: 'text/csv',
    bytes: [1, 2],
  );

  test('should hand the file over to the system dialog', () async {
    final asked = <Object>[];
    final saver = FilePickerSaver(
      open: ({required fileName, required bytes, required mimeType}) async {
        asked.addAll([fileName, bytes, mimeType]);
        return Uri.file('/tmp/history.csv');
      },
    );

    expect(await saver.save(file), isTrue);
    expect(asked, ['history.csv', file.bytes, 'text/csv']);
  });

  test('should tell when the dialog is closed', () async {
    final saver = FilePickerSaver(
      open: ({required fileName, required bytes, required mimeType}) async =>
          null,
    );

    expect(await saver.save(file), isFalse);
  });
}
