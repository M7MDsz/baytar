import 'package:baytar/features/auth/demo_access.dart';
import 'package:flutter_test/flutter_test.dart';

// The showcase site's one-tap sign-in: which demo account `?demo=<role>` picks. The values here are made up; the
// real accounts are passed to the showcase build only and never stored in the repository.
void main() {
  const accounts = '{"password":"pw-123",'
      '"ar":{"owner":"owner.ar@test.invalid","vet":"vet.ar@test.invalid","admin":"admin@test.invalid"},'
      '"en":{"owner":"owner.en@test.invalid","vet":"vet.en@test.invalid","admin":"admin@test.invalid"}}';

  ({String email, String password})? pick(String address, {bool english = false}) =>
      DemoAccess.pick(accounts, Uri.parse(address), english: english);

  test('no demo role in the address signs nobody in', () {
    expect(pick('https://x.test/baytar/app/'), isNull);
    expect(pick('https://x.test/baytar/app/?lang=en#/sign-in'), isNull);
  });

  test('the role picks the Arabic account, or the English one in English', () {
    expect(pick('https://x.test/app/?demo=owner#/'), (email: 'owner.ar@test.invalid', password: 'pw-123'));
    expect(pick('https://x.test/app/?demo=vet', english: true), (email: 'vet.en@test.invalid', password: 'pw-123'));
    expect(pick('https://x.test/app/?demo=ADMIN')?.email, 'admin@test.invalid');
  });

  test('the role can also come after the #', () {
    expect(pick('https://x.test/app/#/sign-in?demo=vet')?.email, 'vet.ar@test.invalid');
  });

  test('an unknown role or a broken account list signs nobody in', () {
    expect(pick('https://x.test/app/?demo=root'), isNull);
    expect(DemoAccess.pick('', Uri.parse('https://x.test/?demo=owner'), english: false), isNull);
    expect(DemoAccess.pick('not json', Uri.parse('https://x.test/?demo=owner'), english: false), isNull);
    expect(DemoAccess.pick('{"ar":{"owner":"a@test.invalid"}}', Uri.parse('https://x.test/?demo=owner'), english: false),
        isNull);
  });
}
