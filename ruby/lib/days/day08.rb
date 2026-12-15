module Aoc
  module Days
    # Day 8 - Word Pass.
    #
    # The seed is extended by one reversed copy per step. After n steps the
    # string has length
    #
    #   L(n) = |seed| + 1 + 2 + ... + n = |seed| + n(n+1)/2
    #
    # so the string itself never has to be built: for a password position we
    # find the step that first reaches it, map the position back into the
    # substring that step copied, and repeat. Every mapping shrinks the
    # position from O(n^2) to O(n), so only a handful of steps are needed even
    # for the part 2 offset of 10^14.
    class Day08 < Puzzle
      def self.day = 8

      # Part 2 shifts the password start by this much.
      SHIFT = 100_000_000_000_000

      def part1(input)
        seed, start, length = parse(input)
        read_password(seed, start, length)
      end

      def part2(input)
        seed, start, length = parse(input)
        read_password(seed, start + SHIFT, length)
      end

      private

      def parse(input)
        values = {}
        input.lines.each do |line|
          case line
          when /\ASeed:\s*(\S+)/
            values[:seed] = Regexp.last_match(1)
          when /\APassword start:\s*(\d+)/
            values[:start] = Regexp.last_match(1).to_i
          when /\APassword length:\s*(\d+)/
            values[:length] = Regexp.last_match(1).to_i
          end
        end
        values.values_at(:seed, :start, :length)
      end

      def read_password(seed, start, length)
        (0...length).map { |offset| character_at(seed, start + offset) }.join
      end

      # Password positions are 1-based.
      def character_at(seed, position)
        base = seed.length

        while position > base
          step = first_step_reaching(base, position)
          before = length_after(base, step - 1)

          # The step appended the reverse of s[step..2*step-1], so walk back
          # from the end of that copied block.
          position = 2 * step - position + before
        end

        seed[position - 1]
      end

      def length_after(base, step)
        base + step * (step + 1) / 2
      end

      # Smallest step n such that the string has at least `position` letters.
      def first_step_reaching(base, position)
        low = 1
        high = position

        while low < high
          mid = (low + high) / 2
          if length_after(base, mid) >= position
            high = mid
          else
            low = mid + 1
          end
        end

        low
      end
    end
  end
end
