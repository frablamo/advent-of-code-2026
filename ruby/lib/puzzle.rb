module Aoc
  # Base class for a single Advent of Code day.
  class Puzzle
    def self.day
      raise NotImplementedError, "#{name}.day must return the 1-based day number"
    end

    def part1(_input)
      raise NotImplementedError, "#{self.class}#part1 is not implemented"
    end

    def part2(_input)
      raise NotImplementedError, "#{self.class}#part2 is not implemented"
    end
  end
end
