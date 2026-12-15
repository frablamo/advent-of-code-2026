module Aoc
  module Days
    # Day 4 - Perilous Pier.
    #
    # part1: every line is a separate barcode.
    # part2: the newlines are noise; all lines form one giant barcode.
    class Day04 < Puzzle
      def self.day = 4

      def part1(input)
        barcodes(input).sum { |barcode| min_instructions(barcode) }
      end

      def part2(input)
        min_instructions(input.gsub(/\s+/, ""))
      end

      private

      def barcodes(input)
        input.lines.map(&:chomp).reject(&:empty?)
      end

      # Smallest period p such that every residue class mod p contains at
      # most one known colour. '?' imposes no constraint.
      def min_instructions(barcode)
        known = []
        barcode.each_char.with_index do |char, index|
          known << [index, char] unless char == "?"
        end

        # No known colours, or only one: a single instruction is enough.
        return 1 if known.size < 2

        # Above the span of known positions no two are congruent mod p.
        max_period = known.last[0] - known.first[0] + 1

        (1..max_period).each do |period|
          return period if valid_period?(known, period)
        end

        max_period
      end

      def valid_period?(known, period)
        seen = Array.new(period)

        known.each do |index, char|
          residue = index % period
          if seen[residue].nil?
            seen[residue] = char
          elsif seen[residue] != char
            return false
          end
        end

        true
      end
    end
  end
end
