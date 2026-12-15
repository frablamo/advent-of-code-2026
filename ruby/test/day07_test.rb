require_relative "test_helper"

class Day07Test < Minitest::Test
  # Every instruction is a linear equation, so X can be pinned down even when
  # it only appears as a dependency and the definitions form a cycle.
  PART2_EXAMPLE = <<~LOCATIONS
    P is at 1,2
    M is between A and P
    M is between A and B
    X is between B and SHOVEL
    SHOVEL is at 10,6
  LOCATIONS

  def setup
    @day = Aoc::Days::Day07.new
    @sample = Aoc::Input.read(7, kind: :sample)
  end

  def test_part1_sample
    assert_equal "10185,13797", @day.part1(@sample)
  end

  def test_part2_example
    assert_equal "5.5,4", @day.part2(PART2_EXAMPLE)
  end
end
