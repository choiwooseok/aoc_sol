import 'dart:collection';
import 'dart:io';
import 'dart:math' show max, min;

const traces = {
  '|': (ends: 'UD', time: 2),
  '-': (ends: 'LR', time: 3),
  'F': (ends: 'DR', time: 5),
  '7': (ends: 'DL', time: 7),
  'L': (ends: 'UR', time: 11),
  'J': (ends: 'UL', time: 13),
};

const directions = [
  (-1, 0, 'U', 'D'),
  (1, 0, 'D', 'U'),
  (0, -1, 'L', 'R'),
  (0, 1, 'R', 'L'),
];

typedef StepCallback =
    void Function(
      List<List<String>> board,
      int r,
      int c,
      List<String> candidates,
    );

List<List<String>> repair(List<String> lines, {StepCallback? onStep}) {
  final border = List.filled(lines.first.length + 2, '#');
  final board = [
    border,
    for (final line in lines) ['#', ...line.split(''), '#'],
    border,
  ];

  final pending = Queue<(int, int)>();
  for (var r = 1; r <= lines.length; r++) {
    for (var c = 1; c <= lines.first.length; c++) {
      if (board[r][c] == '.') pending.add((r, c));
    }
  }

  while (pending.isNotEmpty) {
    final (r, c) = pending.removeFirst();
    if (board[r][c] != '.') continue;

    final candidates = traces.keys.where((shape) {
      for (final (dr, dc, end, opposite) in directions) {
        final neighbor = board[r + dr][c + dc];
        if (neighbor == '.') continue;
        final connects = traces[neighbor]?.ends.contains(opposite) ?? false;
        if (traces[shape]!.ends.contains(end) != connects) return false;
      }
      return true;
    }).toList();

    if (candidates.length == 1) board[r][c] = candidates.single;
    onStep?.call(board, r, c, candidates);

    if (candidates.length != 1) continue;
    for (final (dr, dc, _, _) in directions) {
      if (board[r + dr][c + dc] == '.') pending.add((r + dr, c + dc));
    }
  }

  return board;
}

int printTime(List<List<String>> board) {
  var total = 0;
  for (var r = 1; r < board.length - 1; r++) {
    for (var c = 1; c < board[r].length - 1; c++) {
      final time = traces[board[r][c]]?.time ?? 0;
      total += time * (r + 1000 * (c - 1));
    }
  }
  return total;
}

int part1(List<String> lines, {StepCallback? onStep}) =>
    printTime(repair(lines, onStep: onStep));

typedef CircuitStep =
    void Function(
      List<List<String>> board,
      int index,
      Map<int, Set<int>> linked,
      int components,
      int? rejectedNeighbor,
    );

int part2(List<String> lines, {CircuitStep? onStep}) {
  final board = repair(lines);
  final width = board.first.length;
  final tiles = board.expand((row) => row).toList();
  final offsets = {
    for (final (dr, dc, end, _) in directions) end: dr * width + dc,
  };
  final possible = <int, Set<int>>{};
  final linked = <int, Set<int>>{};

  for (var i = 0; i < tiles.length; i++) {
    if (tiles[i] == '#') continue;
    final ends = traces[tiles[i]]?.ends ?? 'UDLR';
    possible[i] = {
      for (final end in ends.split(''))
        if (tiles[i + offsets[end]!] != '#') i + offsets[end]!,
    };
    linked[i] = {};
  }

  final parent = List.generate(tiles.length, (i) => i);
  var components = possible.length;
  int root(int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  final pending = {
    for (final i in possible.keys)
      if (tiles[i] != '.') i,
    for (final i in possible.keys)
      if (tiles[i] == '.') i,
  };
  while (pending.isNotEmpty) {
    var changed = false;
    for (final i in pending.toList()) {
      final edges = possible[i]!;
      final fixed = linked[i]!;
      for (final j in edges.difference(fixed)) {
        final blocked =
            fixed.length == 2 ||
            linked[j]!.length == 2 ||
            !possible[j]!.contains(i);
        final closesLoop = !blocked && components > 1 && root(i) == root(j);
        if (blocked || closesLoop) {
          if (closesLoop) onStep?.call(board, i, linked, components, j);
          edges.remove(j);
          possible[j]!.remove(i);
          changed = true;
        }
      }
      if (edges.length < 2) throw StateError('No circuit at tile $i');
      if (edges.length > 2) continue;

      for (final j in edges.difference(fixed)) {
        final a = root(i), b = root(j);
        if (a == b && components > 1) throw StateError('Premature loop');
        if (a != b) {
          parent[a] = b;
          components--;
        }
        fixed.add(j);
        linked[j]!.add(i);
      }
      if (tiles[i] == '.') {
        board[i ~/ width][i % width] = traces.keys.singleWhere(
          (shape) => traces[shape]!.ends
              .split('')
              .every((end) => fixed.contains(i + offsets[end]!)),
        );
        onStep?.call(board, i, linked, components, null);
      }
      pending.remove(i);
      changed = true;
    }
    if (!changed) throw StateError('Unresolved tiles: ${pending.length}');
  }

  if (components != 1) throw StateError('Disconnected circuit');
  return printTime(board);
}

const frameDelay = Duration(milliseconds: 15);

int visualize(List<String> lines, BoardView view) {
  var repaired = 0;
  return part1(
    lines,
    onStep: (board, r, c, candidates) {
      if (candidates.length != 1) return;
      final tile = candidates.single;
      final ends = traces[tile]!.ends;
      view.draw(
        board,
        r,
        c,
        'Part 1  |  복구 ${++repaired}개',
        detail: '확정  $tile(${pipes[tile]})  |  연결 방향 $ends',
      );
      sleep(frameDelay);
    },
  );
}

int visualizePart2(List<String> lines, BoardView view) {
  var repaired = 0;
  var rejected = 0;

  return part2(
    lines,
    onStep: (board, i, linked, components, j) {
      final width = board.first.length;
      final r = i ~/ width, c = i % width;
      final path = <int>{};
      String detail;
      if (j != null) {
        rejected++;
        var current = i;
        while (path.add(current) && current != j) {
          current = linked[current]!.firstWhere((v) => !path.contains(v));
        }
        final direction = directions
            .firstWhere((d) => d.$1 * width + d.$2 == j - i)
            .$3;
        detail = '$direction 방향 제외  |  연결하면 ${path.length}칸짜리 고리';
      } else {
        repaired++;
        final tile = board[r][c];
        detail = '확정  $tile(${pipes[tile]})  |  연결 방향 ${traces[tile]!.ends}';
      }

      view.draw(
        board,
        r,
        c,
        'Part 2  |  복구 $repaired개  |  그룹 $components개',
        detail: '$detail  |  누적 제외 $rejected개',
        path: path,
        target: j,
      );
      sleep(frameDelay);
    },
  );
}

const pipes = {'|': '│', '-': '─', 'F': '┌', '7': '┐', 'L': '└', 'J': '┘'};

class BoardView {
  final ansi = stdout.supportsAnsiEscapes;
  List<String> previous = [];

  void draw(
    List<List<String>> board,
    int r,
    int c,
    String status, {
    required String detail,
    Set<int> path = const {},
    int? target,
  }) {
    final rows = board.length - 2, cols = board.first.length - 2;
    final height = stdout.hasTerminal ? max(1, stdout.terminalLines - 5) : rows;
    final width = stdout.hasTerminal
        ? max(1, stdout.terminalColumns - 1)
        : cols;

    // Place consecutive row ranges side by side when the full board fits.
    const gap = 2;
    final needed = (rows + height - 1) ~/ height;
    final panels = needed * (cols + gap) - gap <= width ? needed : 1;
    final panelHeight = min(height, (rows + panels - 1) ~/ panels);
    final panelWidth = (width - gap * (panels - 1)) ~/ panels;
    final visibleCols = min(cols, panelWidth);
    final displayWidth = min(panelWidth, visibleCols * 2);

    // Keep the viewport stationary until the active tile leaves its page.
    final top = panels > 1
        ? 1
        : min(1 + (r - 1) ~/ panelHeight * panelHeight, rows - panelHeight + 1);
    final left = min(
      1 + (c - 1) ~/ visibleCols * visibleCols,
      cols - visibleCols + 1,
    );
    final frame = ['$status  |  ($r, $c)'];
    final labels = <String>[];
    for (var p = 0; p < panels; p++) {
      final start = top + p * panelHeight;
      labels.add(
        'rows $start-${min(rows, start + panelHeight - 1)}'.padRight(
          displayWidth,
        ),
      );
    }
    if (displayWidth >= 12) frame.add(labels.join(' ' * gap));

    for (var dy = 0; dy < panelHeight; dy++) {
      final line = StringBuffer();
      for (var p = 0; p < panels; p++) {
        if (p > 0) line.write(' ' * gap);
        final y = top + dy + p * panelHeight;
        if (y > rows) break;
        for (var dx = 0; dx < visibleCols; dx++) {
          final x = left + dx;
          final tile = board[y][x];
          final symbol = pipes[tile] ?? (tile == '.' ? '·' : '#');
          final index = y * board.first.length + x;
          if (ansi && r == y && c == x) {
            line.write('\x1b[33m$symbol\x1b[0m');
          } else if (ansi && index == target) {
            line.write('\x1b[31m×\x1b[0m');
          } else if (ansi && path.contains(index)) {
            line.write('\x1b[36m$symbol\x1b[0m');
          } else {
            line.write(symbol);
          }
          // Spread horizontal extensions evenly across the available columns.
          if ((dx + 1) * displayWidth ~/ visibleCols -
                  dx * displayWidth ~/ visibleCols ==
              2) {
            line.write(traces[tile]?.ends.contains('R') == true ? '─' : ' ');
          }
        }
      }
      frame.add(line.toString());
    }
    frame.add(detail);
    render(frame);
  }

  void render(List<String> frame) {
    if (!ansi) {
      print(frame.join('\n'));
      return;
    }
    final out = StringBuffer('\x1b[?2026h');
    for (var i = 0; i < frame.length; i++) {
      if (i >= previous.length || previous[i] != frame[i]) {
        out.write('\x1b[${i + 1};1H${frame[i]}\x1b[K');
      }
    }
    out.write('\x1b[${frame.length + 1};1H');
    if (previous.length != frame.length) out.write('\x1b[J');
    out.write('\x1b[?2026l');
    stdout.write(out);
    previous = frame;
  }
}

void main(List<String> args) {
  final input = File('input.txt').readAsLinesSync();
  final view = args.contains('--visualize') ? BoardView() : null;
  final answer = view == null ? part1(input) : visualize(input, view);
  final result = view == null ? part2(input) : visualizePart2(input, view);
  print('Part1: $answer');
  print('Part2: $result');
}
