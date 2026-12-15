module Aoc
  module Days
    # Day 3 - Foggy Forest.
    #
    # Count squares whose four corners are trees ('#').
    #
    # part1 counts only grid-aligned squares.
    # part2 counts squares at any rotation.
    class Day03 < Puzzle
      def self.day = 3

      def part1(input) = count_aligned_squares(input)

      def part2(input) = count_all_squares(input)

      private

      # --- Part 1: only grid-aligned squares -------------------------------

      # A square of side `side` with its top row at `y` exists when rows
      # `y` and `y + side` both have trees at `x` and `x + side`.
      def count_aligned_squares(input)
        rows = input.lines.map(&:chomp)
        masks = rows.map { |row| row_mask(row) }
        height = masks.size
        width = rows.map(&:length).max || 0

        total = 0
        (1...[height, width].min).each do |side|
          (0...(height - side)).each do |y|
            both = masks[y] & masks[y + side]
            total += popcount(both & (both >> side))
          end
        end
        total
      end

      # --- Part 2: squares at any rotation ---------------------------------

      # A square is described by its top-left vertex A and side vector
      # (dx, dy), with dx > 0 and dy >= 0 so every square is counted once:
      #
      #   A = (x, y)
      #   B = (x + dx,      y + dy)
      #   C = (x + dx - dy, y + dx + dy)
      #   D = (x - dy,      y + dx)
      #
      # For a fixed (dx, dy) each row mask is shifted so that bit x matches
      # the column that row must have a tree in. Intersecting the four masks
      # leaves exactly the x positions where the whole square is trees.
      def count_all_squares(input)
        rows = input.lines.map(&:chomp)
        masks = rows.map { |row| row_mask(row) }
        height = masks.size
        width = rows.map(&:length).max || 0
        limit = [height, width].min

        total = 0
        (1...limit).each do |dx|
          (0...(limit - dx)).each do |dy|
            span = dx + dy
            (0...(height - span)).each do |y|
              top = masks[y]
              right = align(masks[y + dy], dx)
              left = align(masks[y + dx], -dy)
              bottom = align(masks[y + span], dx - dy)
              total += popcount(top & right & left & bottom)
            end
          end
        end
        total
      end

      # --- helpers ---------------------------------------------------------

      # Bit x is set when the row has a tree at column x.
      def row_mask(row)
        row.each_char.with_index.sum do |char, x|
          char == "#" ? (1 << x) : 0
        end
      end

      # Shift `mask` so that bit x refers to column x + offset.
      def align(mask, offset)
        offset >= 0 ? mask >> offset : mask << -offset
      end

      def popcount(value) = value.to_s(2).count("1")
    end
  end
end
