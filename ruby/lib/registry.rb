module Aoc
  # Map of day number -> puzzle instance. Add new days here.
  def self.registry
    [Days::Day01, Days::Day02, Days::Day03, Days::Day04, Days::Day05, Days::Day06, Days::Day07, Days::Day08,
     Days::Day09, Days::Day10, Days::Day11, Days::Day12].to_h { |klass| [klass.day, klass.new] }
  end
end
