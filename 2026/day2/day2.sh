#! /bin/bash

waypoints=roygbv
program=$(<"${1:-input.txt}")
counts=(0 0 0 0 0 0)

current=0
part1=0

for ((i = 0; i < ${#program}; i++)); do
  color=${program:i:1}
  prefix=${waypoints%%"$color"*}
  next=${#prefix}

  ((part1 += (next - current + 5) % 6 + 1))
  ((counts[next] += 1))
  current=$next
done

current=0
part2=0

for next in 0 5 4 3 2 1; do
  count=${counts[next]}
  ((count == 0)) && continue

  ((part2 += (next - current + 5) % 6 + 1 + (count - 1) * 6))
  current=$next
done

printf 'Part1: %d\nPart2: %d\n' "$part1" "$part2"
