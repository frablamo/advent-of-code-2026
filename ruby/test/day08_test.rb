require_relative "test_helper"

class Day08Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day08.new
    @sample = Aoc::Input.read(8, kind: :sample)
  end

  def test_part1_sample
    assert_equal "dceacbed", @day.part1(@sample)
  end

  def test_part2_example
    assert_equal "edebcaac", @day.part2(@sample)
  end
end
