import 'dart:io';

int pressButton(int value, String button) {
  if (button == 'oct') return int.parse(value.toRadixString(8));
  if (button == 'bksp') return value ~/ 10;
  if (button.startsWith('*')) return value * int.parse(button.substring(1));
  if (button.startsWith('/')) return value ~/ int.parse(button.substring(1));
  if (button.contains('->')) {
    final [from, to] = button.split('->');
    return int.parse(value.toString().replaceAll(from, to));
  }
  return value == 0 ? int.parse(button) : int.parse('$value$button');
}

int part1(List<String> buttons) {
  final reachable = <int>{};

  void dfs(int value, int presses) {
    reachable.add(value);
    if (presses == 3) return;

    for (final button in buttons) {
      dfs(pressButton(value, button), presses + 1);
    }
  }

  dfs(0, 0);
  return reachable.fold(0, (sum, value) => sum + value);
}

int part2(List<String> buttons) {
  final reachable = <int>{0};
  final stack = [0];
  var sum = 0;

  while (stack.isNotEmpty) {
    final value = stack.removeLast();
    sum += value;

    for (final button in buttons) {
      final next = pressButton(value, button);
      if (next > 9999) continue;
      if (reachable.add(next)) stack.add(next);
    }
  }

  return sum;
}

void main() {
  final input = File('input.txt').readAsStringSync();
  final buttons = input
      .trim()
      .split(RegExp(r'\s+'))
      .map((button) => button.substring(1, button.length - 1))
      .toList();

  print('Part1: ${part1(buttons)}');
  print('Part2: ${part2(buttons)}');
}
