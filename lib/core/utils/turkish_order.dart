const _alphabet = 'aâbcçdefgğhıiîjklmnoöpqrsştuûüvwxyz';

/// Alphabetical order in Turkish, for example `Çorum` before `Denizli`.
int compareTurkish(String a, String b) {
  final left = _ranks(a);
  final right = _ranks(b);
  for (var i = 0; i < left.length && i < right.length; i++) {
    final order = left[i].compareTo(right[i]);
    if (order != 0) return order;
  }
  return left.length.compareTo(right.length);
}

/// Characters outside the alphabet, such as spaces, come first.
List<int> _ranks(String text) => text
    .replaceAll('I', 'ı')
    .replaceAll('İ', 'i')
    .toLowerCase()
    .split('')
    .map(_alphabet.indexOf)
    .toList();
