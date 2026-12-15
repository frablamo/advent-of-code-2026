require_relative "test_helper"

class Day09Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day09.new
    @sample = Aoc::Input.read(9, kind: :sample)
  end

  def test_part1_sample
    assert_equal 290_521, @day.part1(@sample)
  end

  def test_part2_sample
    assert_equal 662_985, @day.part2(@sample)
  end

  def test_tiny_board
    input = <<~GRID.chomp
      F-7
      |#|
      L-J
    GRID

    assert_equal 50_104, @day.part1(input)
    assert_equal 50_104, @day.part2(input)
  end

  def test_larger_board_with_ambiguous_traces
    input = <<~GRID.chomp
      ..........
      .|.F..|...
      ..|....-..
      ...L.F-..J
      L...#...-.
      .....-...|
      ..7#L..|..
      |.........
      ..||..-.-.
      ..........
    GRID

    assert_equal 1_853_455, @day.part1(input)
    assert_equal 2_663_193, @day.part2(input)
  end
end
