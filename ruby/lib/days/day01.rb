module Aoc
  module Days
    # Day 1 - three most/least frequent values.
    #
    # part1 returns the three most repeated values together with their product.
    # part2 returns the product of the three least common values.
    class Day01 < Puzzle
      def self.day = 1

      # { values: [most frequent, ...], product: ... }
      def part1(input)
        values = top_values(input)
        { values: values, product: product(values) }
      end

      # Product of the three least common values.
      def part2(input) = product(bottom_values(input))

      private

      # [value, count] pairs sorted by count desc, then value asc, top 3.
      def top_values(input)
        numbers(input)
          .tally
          .sort_by { |value, count| [-count, value] }
          .first(3)
          .map(&:first)
      end

      # [value, count] pairs sorted by count asc, then value asc, bottom 3.
      def bottom_values(input)
        numbers(input)
          .tally
          .sort_by { |value, count| [count, value] }
          .first(3)
          .map(&:first)
      end

      def product(values) = values.inject(1, :*)

      def numbers(input)
        input.lines.map(&:to_i)
      end
    end
  end
end
