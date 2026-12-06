import 'dart:collection';
import 'dart:io';
import 'dart:math';

class Graph {
  final _adj = <int, Set<int>>{};

  Graph();

  Iterable<int> get vertices => _adj.keys;

  int degree(int vertex) => _adj[vertex]!.length;

  factory Graph.fromWires(List<List<String>> wires) {
    final graph = Graph();

    for (final wire in wires) {
      final [src, ngh] = wire.first.split('-');
      final vertex = int.parse(src);
      for (final neighbor in [ngh, ...wire.skip(1)]) {
        graph.addEdge(vertex, int.parse(neighbor));
      }
    }
    return graph;
  }

  void addEdge(int a, int b) {
    (_adj[a] ??= <int>{}).add(b);
    (_adj[b] ??= <int>{}).add(a);
  }

  List<List<int>> gridRows() {
    if (vertices.isEmpty) return [];
    if (vertices.length == 1)
      return [
        [vertices.single],
      ];

    final size = sqrt(vertices.length).toInt();
    final rows = <List<int>>[];
    var row = _findTopRow(size);
    final printed = <int>{};

    for (var idx = 0; idx < size; idx++) {
      rows.add(row);
      if (idx == size - 1) break;

      printed.addAll(row);
      final nextRow = <int>[];
      for (final vertex in row) {
        final below = _adj[vertex]!.firstWhere(
          (neighbor) => !printed.contains(neighbor),
        );
        nextRow.add(below);
      }
      row = nextRow;
    }
    return rows;
  }

  List<int> _findTopRow(int size) {
    final topLeft = vertices.where((vertex) => degree(vertex) == 2).reduce(min);
    var prev = topLeft;
    var curr = _adj[topLeft]!.first;
    final row = [prev, curr];

    while (row.length < size) {
      final next = _adj[curr]!.firstWhere(
        (neighbor) => neighbor != prev && degree(neighbor) < 4,
      );
      row.add(next);
      prev = curr;
      curr = next;
    }
    return row;
  }

  Map<int, int> distFrom(int startVertex) {
    final dists = {startVertex: 0};
    final queue = Queue<int>()..add(startVertex);

    while (queue.isNotEmpty) {
      final vertex = queue.removeFirst();
      for (final neighbor in _adj[vertex]!) {
        if (dists.containsKey(neighbor)) continue;
        dists[neighbor] = dists[vertex]! + 1;
        queue.add(neighbor);
      }
    }
    return dists;
  }
}

int part1(Graph graph) {
  final vertices = graph.vertices;
  if (vertices.length == 1) return vertices.single;

  final cornerDistances = [
    for (final vertex in vertices)
      if (graph.degree(vertex) == 2) graph.distFrom(vertex),
  ];

  var bestDistance = vertices.length;
  var center = vertices.first;
  for (final vertex in vertices) {
    var maxCornerDistance = 0;
    for (final distances in cornerDistances) {
      final distance = distances[vertex]!;
      if (distance > maxCornerDistance) maxCornerDistance = distance;
    }
    if (maxCornerDistance < bestDistance) {
      bestDistance = maxCornerDistance;
      center = vertex;
    }
  }

  return center;
}

Point<int> part2(Graph graph, Map<int, Point<int>> anchors, int target) {
  final rows = graph.gridRows();
  final positions = {
    for (var y = 0; y < rows.length; y++)
      for (var x = 0; x < rows[y].length; x++) rows[y][x]: Point(x, y),
  };
  final origin = anchors.entries.first;
  final gridOrigin = positions[origin.key]!;

  for (final swapAxes in [false, true]) {
    for (final xSign in [1, -1]) {
      for (final ySign in [1, -1]) {
        Point<int> coordinatesOf(int vertex) {
          final offset = positions[vertex]! - gridOrigin;
          final x = swapAxes ? offset.y : offset.x;
          final y = swapAxes ? offset.x : offset.y;
          return origin.value + Point(xSign * x, ySign * y);
        }

        if (anchors.entries.every(
          (anchor) => coordinatesOf(anchor.key) == anchor.value,
        )) {
          return coordinatesOf(target);
        }
      }
    }
  }
  return Point(-1, -1);
}

void main() {
  final input = File(
    'input.txt',
  ).readAsLinesSync().map((e) => e.split(',')).toList();

  final graph = Graph.fromWires(input);
  print('Part1: ${part1(graph)}');

  final target = part2(graph, {
    1: Point(47, 30),
    2: Point(29, 59),
    3: Point(56, 35),
  }, 2026);
  print('Part2: ${target.x},${target.y}');
}
