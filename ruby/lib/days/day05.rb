module Aoc
  module Days
    # Day 5 - Rhythmic Factory.
    #
    # Explore every value the fancy microwave can display after a limited
    # number of button presses, starting from 0.
    class Day05 < Puzzle
      def self.day = 5

      MAX_PRESSES = 3
      MAX_DIGITS = 4
      SCREEN_LIMIT = 10**MAX_DIGITS - 1

      def part1(input)
        values = reachable(input, limit: MAX_PRESSES)
        values.sum
      end

      def part2(input)
        values = reachable(input)
        values.sum
      end

      private

      # Values reachable in at most `limit` presses. `limit` nil means any
      # number of presses; the four-digit screen keeps the search finite.
      def reachable(input, limit: nil)
        buttons = input.scan(/\[[^\]]+\]/).map { |button| button[1..-2] }

        seen = { 0 => true }
        frontier = [0]
        presses = 0

        until frontier.empty? || (limit && presses >= limit)
          next_frontier = []
          frontier.each do |value|
            buttons.each do |button|
              result = press(button, value)
              next if result > SCREEN_LIMIT
              next if seen.key?(result)

              seen[result] = true
              next_frontier << result
            end
          end
          frontier = next_frontier
          presses += 1
        end

        seen.keys
      end

      def press(button, value)
        case button
        when "oct" then value.to_s(8).to_i
        when "bksp" then value < 10 ? 0 : value / 10
        when /\A\*(.+)\z/ then value * Regexp.last_match(1).to_i
        when %r{\A/(.+)\z} then value / Regexp.last_match(1).to_i
        when /\A(\d+)->(\d+)\z/
          from = Regexp.last_match(1)
          to = Regexp.last_match(2)
          value.to_s.gsub(from, to).to_i
        when /\A(\d+)\z/
          digit = Regexp.last_match(1)
          value.zero? ? digit.to_i : "#{value}#{digit}".to_i
        else
          raise ArgumentError, "unknown button: [#{button}]"
        end
      end
    end
  end
end
