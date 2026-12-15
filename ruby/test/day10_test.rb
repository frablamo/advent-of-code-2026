require_relative "test_helper"

class Day10Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day10.new
    @sample = Aoc::Input.read(10, kind: :sample)
  end

  def test_part1_sample
    assert_equal 48_384, @day.part1(@sample)
  end

  def test_part2_sample
    assert_equal 11_424, @day.part2(@sample)
  end

  def test_part2_broadcast_moves_robots_together
    input = <<~GRID.chomp
      #########
      #@.#@...#
      #S.#S...#
      #########
    GRID

    assert_equal 2, @day.part1(input)
    assert_equal 1, @day.part2(input)
  end

  def test_single_region
    input = <<~GRID.chomp
      #######
      #@....#
      #.###.#
      #...#S#
      #######
    GRID

    assert_equal 6, @day.part1(input)
  end

  def test_shelters_must_be_distinct
    input = <<~GRID.chomp
      #######
      #@....#
      #.###.#
      #S..S@#
      #######
    GRID

    assert_equal 3, @day.part1(input)
  end
end
