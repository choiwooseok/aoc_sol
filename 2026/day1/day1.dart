import 'dart:io';

int part1(Map<int, int> freqs) {
  final result = 
    (freqs.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
    .take(3)
    .fold(1, (p, e) => p * e.key);
  return result;
}

int part2(Map<int, int> freqs) {
  final result = 
    (freqs.entries.toList()..sort((a, b) => a.value.compareTo(b.value)))
    .take(3)
    .fold(1, (p, e) => p * e.key);
  return result;
}

void main() {
  var freqs = <int, int>{};
  for (var s in File('input.txt').readAsLinesSync()) freqs.update(int.parse(s), (v) => v + 1, ifAbsent: () => 1);
  print('Part1: ${part1(freqs)}');
  print('Part2: ${part2(freqs)}');
}
