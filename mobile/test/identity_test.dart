import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/identity_store.dart';

void main() {
  test('blocked houses survive save and load', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = IdentityStore(prefs);
    final id = store.load();
    expect(id.blocked, isEmpty);
    store.save(id.copyWith(blocked: {'house-a', 'house-b'}));
    expect(IdentityStore(prefs).load().blocked, {'house-a', 'house-b'});
    store.save(id.copyWith(blocked: {'house-b'}));
    expect(IdentityStore(prefs).load().blocked, {'house-b'});
  });

  test('identities saved before blocking existed load with an empty list', () async {
    SharedPreferences.setMockInitialValues({
      'snowvill.identity.v1':
          '{"installId":"00000000-0000-4000-8000-000000000000","owners":{},"houses":{},"villages":[]}',
    });
    final id = IdentityStore(await SharedPreferences.getInstance()).load();
    expect(id.installId, '00000000-0000-4000-8000-000000000000');
    expect(id.blocked, isEmpty);
  });
}
