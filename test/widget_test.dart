// Construction smoke test only: the live app's providers require Firebase.
// startup_gate_test.dart exercises the actual asynchronous first-frame flow
// with injected fake services, including initialization failures.
import 'package:boyce_armory/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BoyceArmoryApp can be constructed', () {
    expect(const BoyceArmoryApp(), isA<BoyceArmoryApp>());
  });
}
