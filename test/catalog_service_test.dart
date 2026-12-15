import 'package:dahab_hotels/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getCatalog falls back to the saved copy when the server fails',
      () async {
    // flutter_test answers every HTTP request with 400, so this runs the real
    // ApiService and exercises the fallback inside getCatalog.
    final result = await ApiService().getCatalog();

    expect(result.isSavedCopy, isTrue);
    expect(result.hotels.length, 35);
    expect(result.message, contains('Showing the saved copy of the list'));
  });
}
