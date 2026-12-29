import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/widgets/user_avatar.dart';

void main() {
  test('baş harfler Türkçe kurala göre yazılır', () {
    const expected = {
      'Ayşe Yılmaz': 'AY',
      'ismail çağrı ışık': 'İI',
      'Şule': 'Ş',
      '  Ali   Can  ': 'AC',
    };
    expected.forEach((name, initials) {
      expect(UserAvatar.initialsOf(name), initials);
    });
  });
}
