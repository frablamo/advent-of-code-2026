module Aoc
  module Days
    # Day 9 - Peaceful Parlor.
    #
    # Every non-obstruction tile is a trace that connects in exactly two
    # directions. Known trace tiles therefore force those two connections, and
    # a damaged tile can only connect in directions that lead to another
    # non-obstruction tile.
    #
    # Part 1 repeatedly propagates two facts between neighbouring tiles:
    #
    #   * a connection that one tile must have must be answered by its neighbour
    #   * a connection one tile cannot have is impossible for its neighbour too
    #
    # Whenever a damaged tile is left with exactly two possible directions, or
    # has already been forced in two directions, its shape is known. Repeating
    # this until nothing changes leaves every trace that can be deduced.
    #
    # Part 2 adds the global fact that all traces form one closed loop. Fixed
    # connections form paths; if both ends of a path touch, joining them would
    # close a loop too early, so that edge is forbidden. When the local rules
    # and the loop rule are not enough, a small backtracking search finishes
    # the board.
    class Day09 < Puzzle
      def self.day = 9

      # Bits for the four directions. The opposite of each direction is the
      # reciprocal connection between two neighbouring tiles.
      UP = 1
      DOWN = 2
      LEFT = 4
      RIGHT = 8
      ALL_DIRECTIONS = UP | DOWN | LEFT | RIGHT
      OPPOSITE = { UP => DOWN, DOWN => UP, LEFT => RIGHT, RIGHT => LEFT }.freeze

      DIRECTIONS = [
        [-1, 0, UP],
        [1, 0, DOWN],
        [0, -1, LEFT],
        [0, 1, RIGHT]
      ].freeze

      CONNECTIONS = {
        "|" => UP | DOWN,
        "-" => LEFT | RIGHT,
        "F" => DOWN | RIGHT,
        "7" => DOWN | LEFT,
        "L" => UP | RIGHT,
        "J" => UP | LEFT
      }.freeze

      BASE_TIME = {
        "|" => 2,
        "-" => 3,
        "F" => 5,
        "7" => 7,
        "L" => 11,
        "J" => 13
      }.freeze

      def part1(input)
        grid = parse(input)
        _height, _width, possible, forced, _trace_count = initial_state(grid)
        raise ArgumentError, "mainboard has no valid repair" unless propagate!(grid, possible, forced)

        print_time(grid, forced)
      end

      def part2(input)
        grid = parse(input)
        _height, _width, possible, forced, trace_count = initial_state(grid)
        solved = search(grid, possible, forced, trace_count)
        raise ArgumentError, "mainboard has no single-loop repair" unless solved

        print_time(grid, solved)
      end

      private

      def parse(input)
        input.lines(chomp: true).map(&:chars)
      end

      def print_time(grid, forced)
        total = 0
        grid.each_with_index do |row, r|
          row.each_with_index do |cell, c|
            next if cell == "#"

            shape = trace_for(forced[r][c])
            next unless shape

            total += BASE_TIME.fetch(shape) * (1 + r + 1000 * c)
          end
        end
        total
      end

      def initial_state(grid)
        height = grid.length
        width = grid.first.length
        possible = Array.new(height) { Array.new(width, 0) }
        forced = Array.new(height) { Array.new(width, 0) }
        trace_count = 0

        height.times do |r|
          width.times do |c|
            cell = grid[r][c]
            if cell == "#"
              next
            elsif CONNECTIONS.key?(cell)
              mask = CONNECTIONS.fetch(cell)
              possible[r][c] = mask
              forced[r][c] = mask
              trace_count += 1
            else
              mask = 0
              DIRECTIONS.each do |dr, dc, bit|
                nr = r + dr
                nc = c + dc
                next unless nr.between?(0, height - 1) && nc.between?(0, width - 1)
                next if grid[nr][nc] == "#"

                mask |= bit
              end
              possible[r][c] = mask
              trace_count += 1
            end
          end
        end

        [height, width, possible, forced, trace_count]
      end

      # Applies the local degree-2 rules until nothing changes.
      def propagate!(grid, possible, forced)
        height = grid.length
        width = grid.first.length
        changed = true

        while changed
          changed = false

          # A tile with two known connections has its whole shape; a tile with
          # only two remaining possibilities must use both of them.
          height.times do |r|
            width.times do |c|
              next if grid[r][c] == "#"

              must = forced[r][c]
              can = possible[r][c]
              return false if (must & ~can) != 0

              if count_bits(must) == 2
                if can != must
                  possible[r][c] = must
                  can = must
                  changed = true
                end
              elsif count_bits(can) == 2
                if must != can
                  forced[r][c] = can
                  must = can
                  changed = true
                end
              elsif count_bits(must) > 2 || count_bits(can) < 2
                return false
              end
            end
          end

          # Push forced and impossible connections across each shared edge.
          height.times do |r|
            width.times do |c|
              next if grid[r][c] == "#"

              DIRECTIONS.each do |dr, dc, bit|
                nr = r + dr
                nc = c + dc
                next unless nr.between?(0, height - 1) && nc.between?(0, width - 1)
                next if grid[nr][nc] == "#"

                reciprocal = OPPOSITE.fetch(bit)

                if (forced[r][c] & bit) != 0
                  return false if (possible[nr][nc] & reciprocal) == 0

                  if (forced[nr][nc] & reciprocal) == 0
                    forced[nr][nc] |= reciprocal
                    changed = true
                  end
                end

                if (possible[r][c] & bit) == 0 && (possible[nr][nc] & reciprocal) != 0
                  return false if (forced[nr][nc] & reciprocal) != 0

                  possible[nr][nc] &= ~reciprocal
                  changed = true
                end
              end
            end
          end
        end

        true
      end

      # Forbids closing a path into a loop unless that loop contains every
      # trace. Returns :invalid, :changed, or :unchanged.
      def apply_loop_rule!(grid, possible, forced, trace_count)
        height = grid.length
        width = grid.first.length
        visited = Array.new(height) { Array.new(width, false) }
        changed = false

        height.times do |r|
          width.times do |c|
            next if grid[r][c] == "#" || visited[r][c] || forced[r][c].zero?

            vertices = []
            endpoints = []
            stack = [[r, c]]
            visited[r][c] = true

            until stack.empty?
              cr, cc = stack.pop
              vertices << [cr, cc]
              degree = count_bits(forced[cr][cc])
              endpoints << [cr, cc] if degree == 1

              DIRECTIONS.each do |dr, dc, bit|
                next if (forced[cr][cc] & bit) == 0

                nr = cr + dr
                nc = cc + dc
                next if nr < 0 || nr >= height || nc < 0 || nc >= width
                next if visited[nr][nc]

                visited[nr][nc] = true
                stack << [nr, nc]
              end
            end

            size = vertices.length

            if endpoints.empty?
              # Every tile in this component already has two connections, so it
              # is a closed loop. It may only be the one loop covering the board.
              return :invalid if size < trace_count
            elsif endpoints.length == 2
              first = endpoints[0]
              second = endpoints[1]

              if adjacent?(first, second)
                head_r, head_c = first
                tail_r, tail_c = second
                dr = tail_r - head_r
                dc = tail_c - head_c
                bit = direction_bit(dr, dc)
                reciprocal = OPPOSITE.fetch(bit)

                # If this is the path's existing edge, there is no second edge
                # to add; two neighbouring tiles only share one side.
                next if (forced[head_r][head_c] & bit) != 0

                if size == trace_count
                  # All traces are already on this path, so it must close.
                  return :invalid if (possible[head_r][head_c] & bit) == 0
                  return :invalid if (possible[tail_r][tail_c] & reciprocal) == 0

                  unless (forced[head_r][head_c] & bit) != 0
                    forced[head_r][head_c] |= bit
                    changed = true
                  end
                  unless (forced[tail_r][tail_c] & reciprocal) != 0
                    forced[tail_r][tail_c] |= reciprocal
                    changed = true
                  end
                else
                  if (possible[head_r][head_c] & bit) != 0
                    possible[head_r][head_c] &= ~bit
                    changed = true
                  end
                  if (possible[tail_r][tail_c] & reciprocal) != 0
                    possible[tail_r][tail_c] &= ~reciprocal
                    changed = true
                  end
                end
              end
            else
              return :invalid
            end
          end
        end

        changed ? :changed : :unchanged
      end

      def reduce!(grid, possible, forced, trace_count)
        loop do
          return false unless propagate!(grid, possible, forced)

          case apply_loop_rule!(grid, possible, forced, trace_count)
          when :invalid then return false
          when :unchanged then return true
          end
        end
      end

      def search(grid, possible, forced, trace_count)
        return nil unless reduce!(grid, possible, forced, trace_count)

        choice = choose_tile(possible, forced)
        return forced if choice.nil?

        r, c = choice
        shape_choices(forced[r][c], possible[r][c]).each do |shape|
          next_possible = possible.map(&:dup)
          next_forced = forced.map(&:dup)
          next_possible[r][c] = shape
          next_forced[r][c] = shape

          result = search(grid, next_possible, next_forced, trace_count)
          return result if result
        end

        nil
      end

      # Minimum-remaining-values: branch on the undecided tile with the fewest
      # possible shapes.
      def choose_tile(possible, forced)
        best = nil
        best_count = nil

        possible.each_index do |r|
          possible[r].each_index do |c|
            next if count_bits(forced[r][c]) == 2

            can = possible[r][c]
            next if count_bits(can) < 2

            count = shape_choices(forced[r][c], can).length
            if best_count.nil? || count < best_count
              best = [r, c]
              best_count = count
              return best if count == 1
            end
          end
        end

        best
      end

      def shape_choices(must, can)
        free = bits_of(can & ~must)
        need = 2 - count_bits(must)

        case need
        when 0
          [must]
        when 1
          free.map { |bit| must | bit }
        else
          free.combination(2).map { |first, second| first | second }
        end
      end

      def bits_of(mask)
        [UP, DOWN, LEFT, RIGHT].select { |bit| (mask & bit) != 0 }
      end

      def adjacent?(first, second)
        (first[0] - second[0]).abs + (first[1] - second[1]).abs == 1
      end

      def direction_bit(dr, dc)
        return UP if dr == -1
        return DOWN if dr == 1
        return LEFT if dc == -1

        RIGHT
      end

      def count_bits(mask)
        mask.to_s(2).count("1")
      end

      def trace_for(mask)
        return nil unless count_bits(mask) == 2

        CONNECTIONS.key(mask)
      end
    end
  end
end
