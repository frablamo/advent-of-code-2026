module Aoc
  module Days
    # Day 2 - Fulminating Farmland.
    #
    # Waypoints repeat the six-colour cycle "roygbv". Each instruction sends
    # the robot to the next waypoint of that colour, always moving forward.
    #
    # part1 returns the total distance travelled starting from red.
    # part2 rearranges the same instructions greedily (always the colour that
    # moves furthest) and returns the resulting total distance.
    class Day02 < Puzzle
      CYCLE = "roygbv"
      COLORS = CYCLE.each_char.with_index.to_h.freeze

      def self.day = 2

      def part1(input) = distance(input)

      def part2(input)
        remaining = input.gsub(/\s+/, "").chars.tally
        pos = 0
        total = 0

        until remaining.empty?
          colour, steps = best_move(remaining, pos)
          total += steps
          pos = COLORS.fetch(colour)
          remaining[colour] -= 1
          remaining.delete(colour) if remaining[colour].zero?
        end

        total
      end

      private

      # Sum of the forward distances for every instruction, in order.
      def distance(program)
        pos = 0

        program.gsub(/\s+/, "").each_char.sum do |colour|
          target = COLORS.fetch(colour)
          steps = steps_to(target, pos)
          pos = target
          steps
        end
      end

      # Remaining colour that moves furthest from pos, with its distance.
      def best_move(remaining, pos)
        remaining.keys
                 .map { |colour| [colour, steps_to(COLORS.fetch(colour), pos)] }
                 .max_by { |_colour, steps| steps }
      end

      # Forward distance from colour index pos to target, 6 when equal.
      def steps_to(target, pos)
        steps = (target - pos) % CYCLE.length
        steps.zero? ? CYCLE.length : steps
      end
    end
  end
end
