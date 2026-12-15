require_relative "test_helper"

class Day05Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day05.new
    @sample = Aoc::Input.read(5, kind: :sample)
  end

  def test_part1_sample
    assert_equal 4268, @day.part1(@sample)
  end

  def test_part2_sample
    assert_equal 35_332_647, @day.part2(@sample)
  end
end
