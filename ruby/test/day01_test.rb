require_relative "test_helper"

class Day01Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day01.new
    @sample = Aoc::Input.read(1, kind: :sample)
  end

  def test_part1_sample
    assert_equal({ values: [7, 3, 2], product: 42 }, @day.part1(@sample))
  end

  def test_part2_sample
    assert_equal 30, @day.part2(@sample)
  end
end
