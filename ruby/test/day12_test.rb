require_relative "test_helper"

class Day12Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day12.new
    @sample = Aoc::Input.read(12, kind: :sample)
  end

  def test_part1_sample
    assert_equal 19_472_200, @day.part1(@sample)
  end

  def test_part2_sample
    assert_equal 0, @day.part2(@sample)
  end
end
