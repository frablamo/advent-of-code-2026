require_relative "test_helper"

class Day02Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day02.new
    @sample = Aoc::Input.read(2, kind: :sample)
  end

  def test_part1_sample
    assert_equal 16, @day.part1(@sample)
  end

  # The other examples from the part 1 statement.
  def test_part1_statement_examples
    assert_equal 11, @day.part1("roygbv")
    assert_equal 30, @day.part1("vbgyor")
    assert_equal 35, @day.part1("vvvvvv")
  end

  def test_part2_sample
    assert_equal 25, @day.part2(@sample)
  end

  # The examples from the part 2 statement.
  def test_part2_statement_examples
    assert_equal 32, @day.part2("rybryb")
    assert_equal 33, @day.part2("vrvbvg")
    assert_equal 55, @day.part2("groovyyoyo")
    assert_equal 103, @day.part2("roygbvroygbvroygbv")
  end
end
