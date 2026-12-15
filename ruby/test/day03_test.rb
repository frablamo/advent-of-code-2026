require_relative "test_helper"

class Day03Test < Minitest::Test
  def setup
    @day = Aoc::Days::Day03.new
    @sample = Aoc::Input.read(3, kind: :sample)
  end

  # --- Part 1 ------------------------------------------------------------

  def test_part1_sample
    assert_equal 5, @day.part1(@sample)
  end

  def test_part1_single_square_maps
    [
      "#...#\n.....\n.....\n.....\n#...#",
      ".#..#\n.....\n.....\n.#..#\n.....",
      ".....\n.....\n.##..\n.##..\n.....",
      "#.###\n.##.#\n##.##\n.#.#.\n.##.#",
    ].each { |map| assert_equal 1, @day.part1(map) }
  end

  def test_part1_two_square_maps
    [
      "#..#\n.##.\n.##.\n#..#",
      "#...#\n.....\n..#.#\n.....\n#.#.#",
      "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#",
      ".##..\n.##.#\n.....\n#.##.\n..##.",
    ].each { |map| assert_equal 2, @day.part1(map) }
  end

  def test_part1_five_squares_map
    assert_equal 5, @day.part1("#.#.#\n.....\n#.#.#\n.....\n#.#.#")
  end

  def test_part1_thirty_squares_map
    assert_equal 30, @day.part1(Array.new(5, "#####").join("\n"))
  end

  # --- Part 2 ------------------------------------------------------------

  def test_part2_single_square_maps
    [
      "#...#\n.....\n.....\n.....\n#...#",
      ".#...\n....#\n.....\n#....\n...#.",
      "..#..\n.....\n#...#\n.....\n..#..",
      "....#..\n.......\n#......\n.......\n......#\n.......\n..#....",
    ].each { |map| assert_equal 1, @day.part2(map) }
  end

  def test_part2_six_square_maps
    [
      "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#",
      "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..",
    ].each { |map| assert_equal 6, @day.part2(map) }
  end

  def test_part2_five_squares_map
    assert_equal 5, @day.part2("#.###\n.##.#\n##.##\n.#.#.\n.##.#")
  end

  def test_part2_full_seven_by_seven
    assert_equal 196, @day.part2(Array.new(7, "#######").join("\n"))
  end
end
