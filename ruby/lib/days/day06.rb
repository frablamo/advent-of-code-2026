module Aoc
  module Days
    # Day 6 - Obscured Airfield.
    #
    # The manual is an edge list for a square grid graph. Every edge is
    # listed exactly once, in an arbitrary direction. Distances from two
    # adjacent corners recover the coordinates of every light.
    class Day06 < Puzzle
      def self.day = 6

      DEFAULT_ANCHORS = { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }.freeze
      TARGET_ID = 2026

      def part1(input)
        graph = parse(input)
        positions = positions(graph)
        size = Math.sqrt(graph.size).round
        middle = [size / 2, size / 2]

        positions.key(middle)
      end

      def part2(input, anchors: DEFAULT_ANCHORS, target: TARGET_ID)
        graph = parse(input)
        positions = positions(graph)
        return nil unless positions.key?(target)

        transform = find_transform(
          anchors.keys.to_h { |id| [id, positions.fetch(id)] },
          anchors
        )

        apply_transform(transform, positions.fetch(target))
      end

      private

      def parse(input)
        graph = Hash.new { |hash, key| hash[key] = [] }

        input.lines.map(&:strip).reject(&:empty?).each do |line|
          from, neighbours = line.split("-", 2)
          from = from.to_i
          graph[from]
          neighbours.split(",").each do |to|
            to = to.to_i
            graph[from] << to
            graph[to] << from
          end
        end

        graph
      end

      # Intrinsic coordinates for every light, with one corner at (0, 0).
      def positions(graph)
        nodes = graph.keys
        size = Math.sqrt(nodes.size).round
        side = size - 1

        corners = nodes.select { |node| graph[node].length == 2 }
        origin = corners.first
        from_origin = bfs(graph, origin)
        # An adjacent corner is `side` steps away along one axis.
        x_corner = corners.find { |corner| from_origin[corner] == side }
        from_x_corner = bfs(graph, x_corner)

        nodes.to_h do |node|
          x = (from_origin[node] + side - from_x_corner[node]) / 2
          [node, [x, from_origin[node] - x]]
        end
      end

      # Distance map for a BFS rooted at `start`.
      def bfs(graph, start)
        distances = { start => 0 }
        queue = [start]
        head = 0

        until head == queue.length
          node = queue[head]
          head += 1
          graph[node].each do |neighbour|
            next if distances.key?(neighbour)

            distances[neighbour] = distances[node] + 1
            queue << neighbour
          end
        end

        distances
      end

      # The eight rotations/reflections of the square lattice.
      TRANSFORMS = [
        [1, 0, 0, 1], [1, 0, 0, -1], [-1, 0, 0, 1], [-1, 0, 0, -1],
        [0, 1, 1, 0], [0, 1, -1, 0], [0, -1, 1, 0], [0, -1, -1, 0]
      ].freeze

      # Find the rotation/reflection plus translation that sends the intrinsic
      # anchor positions to their given coordinates.
      def find_transform(intrinsic, actual)
        origin_id = intrinsic.keys.first
        origin = intrinsic.fetch(origin_id)
        destination = actual.fetch(origin_id)

        TRANSFORMS.each do |matrix|
          moved = apply_matrix(matrix, origin)
          translation = [destination[0] - moved[0], destination[1] - moved[1]]

          next unless intrinsic.all? do |id, point|
            moved_point = apply_matrix(matrix, point)
            [moved_point[0] + translation[0], moved_point[1] + translation[1]] == actual.fetch(id)
          end

          return { matrix: matrix, translation: translation }
        end

        nil
      end

      def apply_matrix(matrix, point)
        a, b, c, d = matrix
        [a * point[0] + b * point[1], c * point[0] + d * point[1]]
      end

      def apply_transform(transform, point)
        moved = apply_matrix(transform.fetch(:matrix), point)
        translation = transform.fetch(:translation)
        [moved[0] + translation[0], moved[1] + translation[1]]
      end
    end
  end
end
