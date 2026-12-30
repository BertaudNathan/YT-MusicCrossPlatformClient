import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/ui/web_semantics.dart';

void main() {
  testWidgets('should open the semantics tree at once on the web', (
    tester,
  ) async {
    final handle = keepWebSemantics(tester.binding, isWeb: true);

    expect(handle, isNotNull);
    expect(tester.binding.semanticsEnabled, isTrue);
    handle?.dispose();
  }, semanticsEnabled: false);

  testWidgets('should leave it to the system elsewhere', (tester) async {
    expect(keepWebSemantics(tester.binding, isWeb: false), isNull);
    expect(tester.binding.semanticsEnabled, isFalse);
  }, semanticsEnabled: false);
}
