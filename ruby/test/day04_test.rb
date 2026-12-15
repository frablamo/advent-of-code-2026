require_relative "test_helper"

class Day04Test < Minitest::Test
  PART2_SAMPLE = <<~BARCODE
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
  BARCODE

  def setup
    @day = Aoc::Days::Day04.new
    @sample = Aoc::Input.read(4, kind: :sample)
  end

  def test_min_instructions_examples
    assert_equal 3, @day.part1("rgbrgbrgbr")
    assert_equal 2, @day.part1("?rv")
    assert_equal 5, @day.part1("o??v???y")
    assert_equal 4, @day.part1("??bg?v??")
    assert_equal 1, @day.part1("??b?????")
    assert_equal 1, @day.part1("???")
  end

  def test_part1_sample
    assert_equal 16, @day.part1(@sample)
  end

  def test_part2_sample
    assert_equal 16, @day.part2(PART2_SAMPLE)
  end
end
