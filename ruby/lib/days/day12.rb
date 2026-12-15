module Aoc
  module Days
    # Day 12 - Unfathomable Workshop.
    #
    # Every room deployed in mundane mode is a square maze with exactly one
    # door in the middle of each wall. Doors always line up between adjacent
    # rooms, so a path can be described by walking between the four doors of
    # each room, and a room is captured by the 4x4 matrix of shortest door to
    # door distances (nil where two doors are not connected at all).
    #
    # The finished workshop is far too large to build: it is 19^9 rooms on a
    # side. Fortunately it is a substitution system. A room of level k is a
    # 19x19 grid of level k-1 rooms, laid out by the room's name diagram, and
    # the four doors of the resulting block sit in the middle of its sides.
    #
    # The crucial observation is that on the outside of any 19x19 block only
    # the four centre doors lead anywhere. Every other outer door is a dead
    # end, cut off from the rest of the block. So a block of any level behaves
    # exactly like one mundane room with four doors, and is fully described
    # by its own 4x4 distance matrix. That matrix follows from a Dijkstra over
    # the 361 sub-blocks, and nine rounds of that give the finished map.
    class Day12 < Puzzle
      def self.day = 12

      # Start with one mundane room, expand it into room T's 19x19 name
      # diagram, then perform the eight recursive expansions from the
      # statement: nine expansion rounds in total.
      LEVELS = 9
      ENTRANCE = "T"

      # Distance from any empty cell in the leftmost column to any empty cell
      # in the rightmost column of the fully expanded workshop.
      def part1(input)
        rooms = parse(input)
        matrices = rooms.to_h { |name, (_diagram, shape)| [name, mundane_distances(shape)] }

        LEVELS.times do
          matrices = rooms.to_h { |name, (diagram, _shape)| [name, expand(diagram, matrices)] }
        end

        matrices.fetch(ENTRANCE)[0][1]
      end

      # Part two is the closing scene: there is no route to compute, only a
      # "Deliver The Supplies" button whose answer form submits 0.
      def part2(_input) = 0

      private

      # ---- Parsing ------------------------------------------------------
      #
      # Returns name => [name diagram, shape diagram].
      def parse(input)
        lines = input.lines(chomp: true)
        rooms = {}
        i = 0

        while i < lines.length
          match = /\ARoom "(.)":\z/.match(lines[i])
          unless match
            i += 1
            next
          end

          name = match[1]
          i += 1
          i += 1 while blank?(lines[i])
          diagram = block(lines, i)
          i += diagram.length
          i += 1 while blank?(lines[i])
          shape = block(lines, i)
          i += shape.length

          rooms[name] = [diagram, shape]
        end

        rooms
      end

      def blank?(line) = line.nil? || line.strip.empty?

      # Consecutive non-blank lines starting at index i.
      def block(lines, i)
        result = []
        while i < lines.length && !blank?(lines[i])
          result << lines[i].strip
          i += 1
        end
        result
      end

      # ---- Mundane rooms ------------------------------------------------
      #
      # 4x4 door distance matrix for a single room. Entry [p][q] is the number
      # of steps between door p and door q, or nil if they are disconnected.
      # Doors are ordered L, R, U, D.
      def mundane_distances(shape)
        size = shape.length
        middle = size / 2
        doors = {
          "L" => [middle, 0],
          "R" => [middle, size - 1],
          "U" => [0, middle],
          "D" => [size - 1, middle]
        }

        doors.values.map do |start|
          distance = flood(shape, start)
          doors.values.map do |target|
            steps = distance[target[0]][target[1]]
            steps.negative? ? nil : steps
          end
        end
      end

      # Step counts from start to every open cell reachable inside shape.
      def flood(shape, start)
        size = shape.length
        distance = Array.new(size) { Array.new(size, -1) }
        distance[start[0]][start[1]] = 0
        queue = [start]
        head = 0

        while head < queue.length
          row, column = queue[head]
          head += 1
          [[1, 0], [-1, 0], [0, 1], [0, -1]].each do |dr, dc|
            r = row + dr
            c = column + dc
            next unless r.between?(0, size - 1) && c.between?(0, size - 1)
            next unless shape[r][c] == "." && distance[r][c].negative?

            distance[r][c] = distance[row][column] + 1
            queue << [r, c]
          end
        end

        distance
      end

      # ---- Expansion ----------------------------------------------------

      # 4x4 door matrix of a room of the next level up. Its 19x19 name
      # diagram says which lower level rooms fill it; each of those is used as
      # a four door black box with matrix sub[type].
      def expand(diagram, sub)
        size = diagram.length
        middle = size / 2
        order = %w[L R U D]
        slot = ->(row, column, door) { (row * size + column) * 4 + order.index(door) }
        edges = Array.new(size * size * 4) { [] }

        size.times do |row|
          size.times do |column|
            matrix = sub.fetch(diagram[row][column])

            order.each_with_index do |from, i|
              order.each_with_index do |to, j|
                next if i == j
                next if matrix[i][j].nil?

                edges[slot.(row, column, from)] << [slot.(row, column, to), matrix[i][j]]
              end
            end

            if column + 1 < size
              edges[slot.(row, column, "R")] << [slot.(row, column + 1, "L"), 1]
              edges[slot.(row, column + 1, "L")] << [slot.(row, column, "R"), 1]
            end
            if row + 1 < size
              edges[slot.(row, column, "D")] << [slot.(row + 1, column, "U"), 1]
              edges[slot.(row + 1, column, "U")] << [slot.(row, column, "D"), 1]
            end
          end
        end

        outer = {
          "L" => slot.(middle, 0, "L"),
          "R" => slot.(middle, size - 1, "R"),
          "U" => slot.(0, middle, "U"),
          "D" => slot.(size - 1, middle, "D")
        }

        order.map do |from|
          distance = dijkstra(edges, outer.fetch(from))
          order.map do |to|
            steps = distance[outer.fetch(to)]
            steps == Float::INFINITY ? nil : steps
          end
        end
      end

      # ---- Shortest paths -----------------------------------------------

      def dijkstra(edges, source)
        distance = Array.new(edges.length, Float::INFINITY)
        distance[source] = 0
        heap = [[0, source]]

        until heap.empty?
          d, node = heap_pop(heap)
          next if d > distance[node]

          edges[node].each do |neighbour, weight|
            candidate = d + weight
            next unless candidate < distance[neighbour]

            distance[neighbour] = candidate
            heap_push(heap, [candidate, neighbour])
          end
        end

        distance
      end

      def heap_push(heap, item)
        heap << item
        index = heap.length - 1
        while index.positive?
          parent = (index - 1) / 2
          break if heap[parent][0] <= heap[index][0]

          heap[parent], heap[index] = heap[index], heap[parent]
          index = parent
        end
      end

      def heap_pop(heap)
        top = heap.first
        last = heap.pop
        return top if heap.empty?

        heap[0] = last
        index = 0
        loop do
          left = index * 2 + 1
          break if left >= heap.length

          right = left + 1
          child = right < heap.length && heap[right][0] < heap[left][0] ? right : left
          break if heap[index][0] <= heap[child][0]

          heap[index], heap[child] = heap[child], heap[index]
          index = child
        end
        top
      end
    end
  end
end
