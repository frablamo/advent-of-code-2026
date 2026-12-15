# Advent of Code 2026 — Ruby

Minimal scaffold for Advent of Code 2026 with no external gems. Tests use
Minitest from the standard library.

## Requirements

- Ruby 4.0 or newer (pinned in `.ruby-version`)

## Layout

```
bin/aoc            CLI entry point
lib/
  aoc.rb           Requires the rest
  puzzle.rb        Base class for a day
  input.rb         Reads and normalises inputs
  registry.rb      day number -> puzzle instance
  days/day01.rb    Day 1 (most/least frequent values)
  days/day02.rb    Day 2 (waypoint distances)
  days/day03.rb    Day 3 (squares of trees)
  days/day04.rb    Day 4 (shortest barcode instructions)
  days/day05.rb    Day 5 (reachable microwave values)
  days/day06.rb    Day 6 (light coordinates from grid distances)
  days/day07.rb    Day 7 (linear location instructions)
  days/day08.rb    Day 8 (word pass expansion)
  days/day09.rb    Day 9 (peaceful parlor trace repair)
  days/day10.rb    Day 10 (icy expanse robot shelters)
  days/day11.rb    Day 11 (sprawling warehouse)
  days/day12.rb    Day 12 (unfathomable workshop)
test/
  test_helper.rb
  dayNN_test.rb    One test file per day, against its sample
samples/           Example inputs from the puzzle statements (committed)
inputs/            Real puzzle inputs (git-ignored)
```

## Commands

```bash
rake test              # run every test
rake "run[1]"          # run day 1
rake "run[1 2]"        # run days 1 and 2
ruby -Ilib bin/aoc 1   # same as rake "run[1]"
rake "run[1 --sample]" # day 1 against the sample
```

## Adding a day

1. Copy `lib/days/day01.rb` to `lib/days/dayNN.rb` and implement `part1`/`part2`.
2. Add the sample input from the statement to `samples/dayNN.txt`.
3. Register the new class in `lib/registry.rb`.
4. Copy `test/day01_test.rb` to `test/dayNN_test.rb` and update the expected
   values.

## Notes

- `samples/` is committed; `inputs/` is not. Advent of Code asks players not to
  share their personal puzzle inputs.
- No `Gemfile`: everything used here ships with Ruby.
- If `inputs/dayNN.txt` is missing, the runner prints the expected path and
  exits. Use `--sample` to run against the sample instead.
