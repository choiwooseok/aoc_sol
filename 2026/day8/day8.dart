String reverse(String s) {
  return s.split('').reversed.join();
}

String part1(String seed, int start, int length) {
  String result = seed;
  int cnt = 0;
  int idx = 0;

  while (result.length < start + length) {
    result += reverse(result.substring(idx, idx + cnt + 1));
    idx++;
    cnt++;
  }

  return result.substring(start - 1, start - 1 + length);
}

String part2(String seed, int start, int length) {
  final result = StringBuffer();

  for (var i = 0; i < length; i++) {
    var position = start + i;

    while (position > seed.length) {
      var step = 0;
      var end = seed.length;

      while (end < position) {
        step++;
        end += step;
      }

      final distanceFromEnd = end - position;
      position = step + distanceFromEnd;
    }

    result.write(seed[position - 1]);
  }

  return result.toString();
}

void main() {
  // print('Part1: ${part1("abcde", 60, 8)}');
  // print('Part2: ${part2("abcde", 60 + 100000000000000, 8)}');
  print('Part1: ${part1("rvjqnghc", 1239, 16)}');
  print('Part2: ${part2("rvjqnghc", 1239 + 100000000000000, 16)}');
}
