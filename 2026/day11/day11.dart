import 'dart:io';
import 'dart:math';

enum Operation { add, subtractFrom }

enum Comparison { lessThan, greaterThan }

typedef Condition = ({Comparison comparison, int threshold});
typedef Interval = ({int low, int high});
typedef Instruction = ({
  Operation operation,
  int operand,
  Condition? condition,
});

Instruction parseInstruction(String line) {
  final words = line.trim().split(RegExp(r'\s+'));
  if (words case ['acc', '=', var left, var operator, var right, ...var tail]) {
    final (operation, operand) = switch ((left, operator, right)) {
      ('acc', '+', var n) => (Operation.add, int.parse(n)),
      (var n, '-', 'acc') => (Operation.subtractFrom, int.parse(n)),
      _ => throw FormatException('Invalid expression', line),
    };

    final Condition? condition = switch (tail) {
      [] => null,
      ['if', 'acc', '<', var n] => (
        comparison: Comparison.lessThan,
        threshold: int.parse(n),
      ),
      ['if', 'acc', '>', var n] => (
        comparison: Comparison.greaterThan,
        threshold: int.parse(n),
      ),
      _ => throw FormatException('Invalid condition', line),
    };

    return (operation: operation, operand: operand, condition: condition);
  }

  throw FormatException('Invalid instruction', line);
}

int part1(List<Instruction> instructions, int start) {
  var acc = start;
  for (final instruction in instructions) {
    final condition = instruction.condition;
    if (condition != null) {
      final matches = switch (condition.comparison) {
        Comparison.lessThan => acc < condition.threshold,
        Comparison.greaterThan => acc > condition.threshold,
      };
      if (!matches) continue;
    }

    acc = switch (instruction.operation) {
      Operation.add => acc + instruction.operand,
      Operation.subtractFrom => instruction.operand - acc,
    };
  }
  return acc;
}

int part2(List<Instruction> instructions, int target) {
  var candidates = <Interval>[(low: target, high: target)];

  for (final instruction in instructions.reversed) {
    final previous = <Interval>[];
    final condition = instruction.condition;
    for (final range in candidates) {
      final operand = instruction.operand;
      final applied = switch (instruction.operation) {
        Operation.add => (low: range.low - operand, high: range.high - operand),
        Operation.subtractFrom => (
          low: operand - range.high,
          high: operand - range.low,
        ),
      };
      if (condition == null) {
        previous.add(applied);
        continue;
      }

      // The condition is evaluated on the value before the instruction.
      final threshold = condition.threshold;
      previous.addAll(switch (condition.comparison) {
        Comparison.lessThan => [
          (low: applied.low, high: min(applied.high, threshold - 1)),
          (low: max(range.low, threshold), high: range.high),
        ],
        Comparison.greaterThan => [
          (low: max(applied.low, threshold + 1), high: applied.high),
          (low: range.low, high: min(range.high, threshold)),
        ],
      });
    }

    previous.removeWhere((range) => range.low > range.high);
    previous.sort((a, b) => a.low.compareTo(b.low));
    candidates = [];
    for (final range in previous) {
      if (candidates.isEmpty || range.low > candidates.last.high + 1) {
        candidates.add(range);
      } else {
        final last = candidates.last;
        candidates[candidates.length - 1] = (
          low: last.low,
          high: max(last.high, range.high),
        );
      }
    }
  }

  return candidates.fold(
    0,
    (count, range) => count + range.high - range.low + 1,
  );
}

void main() {
  final input = File('input.txt').readAsLinesSync();
  final instructions = [
    for (final line in input)
      if (line.trim().isNotEmpty) parseInstruction(line),
  ];
  print('Part1: ${part1(instructions, 2026)}');
  print('Part2: ${part2(instructions, 2026)}');
}
