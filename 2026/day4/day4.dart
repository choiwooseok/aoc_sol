import 'dart:io';

int fewestInstructions(String barcode) {
  const colors = ['r', 'o', 'y', 'g', 'b', 'v'];
  final slots = barcode.split('');
  final unknowns = [
    for (var i = 0; i < slots.length; i++)
      if (slots[i] == '?') i,
  ];
  var best = slots.length;

  void dfs(int depth) {
    if (depth == unknowns.length) {
      for (var period = 1; period < best; period++) {
        var i = period;
        while (i < slots.length && slots[i] == slots[i - period]) {
          i++;
        }
        if (i == slots.length) {
          best = period;
          break;
        }
      }
      return;
    }

    for (final color in colors) {
      if (best == 1) return;
      slots[unknowns[depth]] = color;
      dfs(depth + 1);
    }
  }

  dfs(0);
  return best;
}

int part1(List<String> lines) {
  var total = 0;
  for (final barcode in lines) {
    total += fewestInstructions(barcode);
  }
  return total;
}

bool canPrintBarcode(String barcode, int patternLength) {
  for (var start = 0; start < patternLength; start++) {
    var color = '?';
    for (var i = start; i < barcode.length; i += patternLength) {
      if (barcode[i] == '?') continue;
      if (color == '?') {
        color = barcode[i];
      } else if (barcode[i] != color) {
        return false;
      }
    }
  }
  return true;
}

int part2(List<String> lines) {
  final barcode = lines.join();
  for (var pattern = 1; pattern < barcode.length; pattern++) {
    if (canPrintBarcode(barcode, pattern)) return pattern;
  }
  return barcode.length;
}

void main() {
  final lines = File('input.txt').readAsLinesSync();

  print('Part1: ${part1(lines)}');
  print('Part2: ${part2(lines)}');
}
