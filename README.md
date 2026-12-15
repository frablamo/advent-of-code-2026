# Advent of Code 2026

Ruby implementation of the Advent of Code 2026 puzzles: one file per day, no
external gems, Minitest from the standard library.

| Folder            | Language | Runner               | Tests       |
| ----------------- | -------- | -------------------- | ----------- |
| [`ruby/`](./ruby) | Ruby 4   | `ruby -Ilib bin/aoc` | `rake test` |

`ruby/day01` implements the top/bottom three IDs example: `part1` returns the
three most frequent IDs, `part2` multiplies the three least common ones.

Conventions:

- `samples/` holds the example inputs from the statements (committed).
- `inputs/` holds personal puzzle inputs (git-ignored).
- Each day is registered in `lib/registry.rb` and has one test file using its
  sample.
