# Advent of Code 2026

Ruby implementation of the Advent of Code 2026 puzzles: one file per day, no
external gems, Minitest from the standard library.

This repository is built through **agentic development**: an AI coding agent
writes the solutions, runs the tests and commits the changes.

| Folder            | Language | Runner               | Tests       |
| ----------------- | -------- | -------------------- | ----------- |
| [`ruby/`](./ruby) | Ruby 4   | `ruby -Ilib bin/aoc` | `rake test` |

## Usage

```bash
cd ruby
rake test                       # run every test
ruby -Ilib bin/aoc              # run every day against inputs/
ruby -Ilib bin/aoc 1            # run a single day
ruby -Ilib bin/aoc --sample 1   # run a day against its sample
```

## Conventions

- `ruby/samples/` holds the example inputs from the statements (committed).
- `ruby/inputs/` holds personal puzzle inputs (git-ignored).
- Each day is registered in `ruby/lib/registry.rb` and has one test file using
  its sample.
