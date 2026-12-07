import 'dart:io';
import 'dart:math';

String part1(List<String> lines) {
  Point<int> parsePoint(String coordinates) {
    final values = coordinates.split(',').map(int.parse).toList();
    return Point(values[0], values[1]);
  }

  final resolved = <String, Point<int>>{};
  final instructions = <String, List<String>>{};
  for (final line in lines) {
    if (line.trim().isEmpty) continue;
    final words = line.trim().split(RegExp(r'\s+'));
    instructions[words.first] = words;
  }

  Point<int> locate(String name) => resolved.putIfAbsent(name, () {
    final words = instructions[name]!;
    switch (words[2]) {
      case 'at':
        return parsePoint(words[3]);
      case 'between':
        final first = locate(words[3]);
        final second = locate(words[5]);
        return Point((first.x + second.x) ~/ 2, (first.y + second.y) ~/ 2);
      default:
        return locate(words[4]) + parsePoint(words[2]);
    }
  });

  final shovel = locate('SHOVEL');
  return '${shovel.x},${shovel.y}';
}

List<int> gaussianElimination(List<List<int>> matrix, int targetColumn) {
  var pivotRow = 0;
  for (var column = 0; column <= targetColumn; column++) {
    final next = matrix.indexWhere((row) => row[column] != 0, pivotRow);
    if (next == -1) continue;

    final pivot = matrix[next];
    matrix[next] = matrix[pivotRow];
    matrix[pivotRow] = pivot;
    for (var i = pivotRow + 1; i < matrix.length; i++) {
      final row = matrix[i];
      final factor = row[column];
      if (factor == 0) continue;

      var divisor = 0;
      for (var j = column; j < row.length; j++) {
        row[j] = pivot[column] * row[j] - factor * pivot[j];
        divisor = divisor.gcd(row[j]);
      }
      if (divisor > 1) {
        for (var j = column + 1; j < row.length; j++) {
          row[j] ~/= divisor;
        }
      }
    }
    pivotRow++;
  }

  return matrix[pivotRow - 1];
}

List<List<int>> buildMatrix(List<String> lines) {
  final rules = lines.map((line) => line.split(' ')).toList();
  final names = <String>{};
  for (final words in rules) {
    names.add(words.first);
    if (words[2] == 'between') {
      names.add(words[3]);
      names.add(words[5]);
    } else if (words[2] != 'at') {
      names.add(words[4]);
    }
  }

  names.remove('X');
  final orderedNames = names.toList()..sort();
  orderedNames.add('X');
  final cols = {for (final (i, name) in orderedNames.indexed) name: i};
  final targetCol = orderedNames.length - 1;
  final xCol = targetCol + 1;
  final yCol = targetCol + 2;

  final matrix = <List<int>>[];
  for (final words in rules) {
    final row = List.filled(orderedNames.length + 2, 0);
    final location = cols[words.first]!;
    if (words[2] == 'between') {
      row[location] = 2;
      row[cols[words[3]]!]--;
      row[cols[words[5]]!]--;
    } else {
      row[location] = 1;
      if (words[2] != 'at') row[cols[words[4]]!]--;
      final values = (words[2] == 'at' ? words[3] : words[2]).split(',');
      row[xCol] = int.parse(values[0]);
      row[yCol] = int.parse(values[1]);
    }
    matrix.add(row);
  }

  return matrix;
}

String part2(List<String> lines) {
  final matrix = buildMatrix(lines);
  final col = matrix.first.length - 3;
  final row = gaussianElimination(matrix, col);
  final coef = row[col];
  return '${row[col + 1] ~/ coef},${row[col + 2] ~/ coef}';
}

void main() {
  final input = File('input.txt').readAsLinesSync();
  print('Part1: ${part1(input)}');
  print('Part2: ${part2(input)}');
}
