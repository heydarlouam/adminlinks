import 'package:adminlinks/core/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group(
    'UserModel page_type round-trip (regression: admin page_type editor)',
    () {
      test('toMap() preserves a comma-separated page_type string', () {
        final user = UserModel.fromMap({
          'id': 'doc-1',
          'fullname': 'Ali',
          'page_type': 'profile,menu,portfolio',
        });

        // The DB column is a comma-separated TEXT; the model parses it fine...
        expect(user.pageType, ['profile', 'menu', 'portfolio']);

        // ...but toJson()/toMap() must emit the SAME string back, otherwise the
        // admin user-management screen (which reads user['page_type'] as String)
        // sees a List and the access editor starts empty.
        expect(user.toMap()['page_type'], 'profile,menu,portfolio');
      });

      test('toMap() page_type is empty string when no access', () {
        final user = UserModel.fromMap({'id': 'doc-2', 'page_type': ''});
        expect(user.pageType, isEmpty);
        expect(user.toMap()['page_type'], '');
      });
    },
  );
}
