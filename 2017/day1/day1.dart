import 'dart:io';

int part1(String input) {
  final d = input.trim().split('').map(int.parse).toList();
  return [
    for (var i = 0; i < d.length; i++)
      if (d[i] == d[(i + 1) % d.length]) d[i],
  ].fold(0, (a, b) => a + b);
}

int part2(String input) {
  final d = input.trim().split('').map(int.parse).toList();
  final half = d.length ~/ 2;
  return [
    for (var i = 0; i < d.length; i++)
      if (d[i] == d[(i + half) % d.length]) d[i],
  ].fold(0, (a, b) => a + b);
}

void main() {
  String input = File('input.txt').readAsStringSync();
  print('Part1: ${part1(input)}');
  print('Part2: ${part2(input)}');
}
