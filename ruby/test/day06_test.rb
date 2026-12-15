require_relative "test_helper"

class Day06Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day06.new
    @sample = Aoc::Input.read(6, kind: :sample)
  end

  def test_part1_sample
    assert_equal 6, @day.part1(@sample)
  end

  def test_part2_example
    anchors = { 1 => [11, 20], 2 => [10, 22], 3 => [12, 20] }

    assert_equal [12, 22], @day.part2(@sample, anchors: anchors, target: 7)
  end
end
