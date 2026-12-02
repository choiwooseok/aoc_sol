import 'dart:io';

const String waypoints = "roygbv";

int _dist(int curr, int next) {
  return curr < next ? next - curr : 6 - (curr - next);
}

int part1(String program) {
  int dist = 0;
  for (int i = 0; i < program.length; i++) {
    dist += _dist(dist % 6, waypoints.indexOf(program[i]));
  }
  return dist;
}

int part2(String program) {
  final counts = List<int>.filled(waypoints.length, 0);
  for (int i = 0; i < program.length; i++) {
    counts[waypoints.indexOf(program[i])]++;
  }

  int current = 0;
  int distance = 0;

  for (int offset = 0; offset < waypoints.length; offset++) {
    final next = (waypoints.length - offset) % waypoints.length;
    final count = counts[next];
    if (count == 0) continue;
    distance += _dist(current, next) + (count - 1) * waypoints.length;
    current = next;
  }
  return distance;
}

void main() {
  String input = File('input.txt').readAsStringSync().trim();
  print('Part1: ${part1(input)}');
  print('Part2: ${part2(input)}');
}
