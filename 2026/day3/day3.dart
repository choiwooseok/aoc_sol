import 'dart:io';

int part1(List<String> grid) {
  final rows = grid.length;
  final cols = grid.first.length;
  var squares = 0;

  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      if (grid[row][col] != '#') continue;

      for (var side = 1; row + side < rows && col + side < cols; side++) {
        final bottom = row + side;
        final right = col + side;
        if (grid[row][right] == '#' &&
            grid[bottom][col] == '#' &&
            grid[bottom][right] == '#') {
          squares++;
        }
      }
    }
  }
  return squares;
}

int part2(List<String> grid) {
  final rows = grid.length;
  final cols = grid.first.length;
  final trees = <({int row, int col})>[];

  bool hasTree(int row, int col) =>
      row >= 0 && row < rows && col >= 0 && col < cols && grid[row][col] == '#';

  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      if (grid[row][col] == '#') trees.add((row: row, col: col));
    }
  }

  var squares = 0;
  for (final start in trees) {
    for (final end in trees) {
      final dr = end.row - start.row;
      final dc = end.col - start.col;

      if (dr < 0 || dc <= 0) continue;

      if (hasTree(start.row + dc, start.col - dr) &&
          hasTree(end.row + dc, end.col - dr)) {
        squares++;
      }
    }
  }
  return squares;
}

void main() {
  final grid = File('input.txt').readAsLinesSync();

  print('Part1: ${part1(grid)}');
  print('Part2: ${part2(grid)}');
}
