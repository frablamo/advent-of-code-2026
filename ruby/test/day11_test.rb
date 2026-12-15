require_relative "test_helper"

class Day11Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day11.new
    @sample = Aoc::Input.read(11, kind: :sample)
  end

  def test_part1_sample
    assert_equal 3545, @day.part1(@sample)
  end

  def test_part2_sample
    assert_equal 40, @day.part2(@sample)
  end

  def test_condition_can_skip_instruction
    input = <<~PROGRAM.chomp
      acc = acc + 1 if acc > 0
      acc = 10 - acc
    PROGRAM

    assert_equal(-2017, @day.part1(input))
    assert_equal 1, @day.part2(input)
  end

  def test_condition_can_run_instruction
    input = <<~PROGRAM.chomp
      acc = acc + 1 if acc < 0
      acc = acc + 10
    PROGRAM

    assert_equal 2036, @day.part1(input)
    assert_equal 1, @day.part2(input)
  end
end
