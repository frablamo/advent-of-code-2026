module Aoc
  module Days
    # Day 10 - Icy Expanse.
    #
    # A region is a set of connected components. Every component in the puzzle
    # input holds exactly one robot and one shelter, so robots never block one
    # another.
    #
    # Part 1 sends instructions to one robot at a time. The total number of
    # instructions is then the sum of the individual path lengths, so we run a
    # BFS from every robot and solve a minimum-cost robot-to-shelter matching
    # with a bitmask DP over shelters.
    #
    # Part 2 broadcasts every instruction to the whole region. Robots move
    # simultaneously, each one following the instruction when it can. A group
    # of independent single-robot mazes driven by one word is a shortest-path
    # problem in the product of their state graphs:
    #
    #   state = one position per robot, action = U/D/L/R
    #
    # Plain BFS on that product explodes, so we use A* with an admissible
    # heuristic built from pattern databases: for every pair of robots,
    # precompute (by backward BFS on the pair's product graph) the exact
    # number of instructions that pair still needs. Any word that solves the
    # whole region also solves each pair, so the maximum over all pairs is a
    # lower bound. That prunes the search to a few hundred states here.
    #
    # Regions are independent, so the answer multiplies their minimums.
    class Day10 < Puzzle
      def self.day = 10

      DIRECTIONS = [[-1, 0], [1, 0], [0, -1], [0, 1]].freeze
      WALL = "#"
      ROBOT = "@"
      SHELTER = "S"
      INF = 1 << 30

      def part1(input)
        regions(input).map { |region| fewest_instructions(region) }.reduce(1, :*)
      end

      def part2(input)
        regions(input).map { |region| broadcast_instructions(region) }.reduce(1, :*)
      end

      private

      # Blank lines separate regions.
      def regions(input)
        input
          .split(/\n[ \t]*\n/)
          .map { |block| block.lines(chomp: true).reject { |line| line.strip.empty? } }
          .reject(&:empty?)
      end

      # ---- Part 1 -------------------------------------------------------

      def fewest_instructions(lines)
        grid = lines.map(&:chars)
        height = grid.length
        width = grid.first.length

        robots = []
        shelters = []

        height.times do |r|
          width.times do |c|
            case grid[r][c]
            when ROBOT then robots << [r, c]
            when SHELTER then shelters << [r, c]
            end
          end
        end

        if robots.length != shelters.length
          raise ArgumentError, "region has #{robots.length} robots but #{shelters.length} shelters"
        end

        distances = robots.map { |r, c| bfs(grid, r, c) }
        costs = robots.each_index.map do |i|
          shelters.map { |sr, sc| distances[i][sr][sc] }
        end

        min_assignment(costs)
      end

      # Shortest number of steps from (start_r, start_c) to every cell, or -1
      # for unreachable cells.
      def bfs(grid, start_r, start_c)
        height = grid.length
        width = grid.first.length
        dist = Array.new(height) { Array.new(width, -1) }
        dist[start_r][start_c] = 0
        queue = [[start_r, start_c]]
        head = 0

        while head < queue.length
          r, c = queue[head]
          head += 1

          DIRECTIONS.each do |dr, dc|
            nr = r + dr
            nc = c + dc
            next unless nr.between?(0, height - 1) && nc.between?(0, width - 1)
            next if dist[nr][nc] != -1
            next if grid[nr][nc] == WALL

            dist[nr][nc] = dist[r][c] + 1
            queue << [nr, nc]
          end
        end

        dist
      end

      # costs[robot][shelter] is the distance, or nil/-1 when unreachable.
      def min_assignment(costs)
        robot_count = costs.length
        shelter_count = costs.first.length
        full = (1 << shelter_count) - 1
        dp = Array.new(full + 1, INF)
        dp[0] = 0

        (0..full).each do |mask|
          next if dp[mask] == INF

          robot = mask.to_s(2).count("1")
          next if robot >= robot_count

          shelter_count.times do |shelter|
            next if (mask & (1 << shelter)) != 0

            distance = costs[robot][shelter]
            next if distance.nil? || distance.negative?

            next_mask = mask | (1 << shelter)
            candidate = dp[mask] + distance
            dp[next_mask] = candidate if candidate < dp[next_mask]
          end
        end

        result = dp[full]
        raise ArgumentError, "no assignment puts every robot in a shelter" if result == INF

        result
      end

      # ---- Part 2 -------------------------------------------------------

      def broadcast_instructions(lines)
        comps = components(lines).select { |component| component[:robot] }
        return 0 if comps.empty?
        return single_robot_distance(comps.first) if comps.length == 1

        places = []
        product = 1
        comps.each do |component|
          places << product
          product *= component[:size]
        end

        pdbs = build_pair_pattern_databases(comps)
        astar_broadcast(comps, places, pdbs)
      end

      # Connected components of movable cells, each with its transition table.
      #
      #   transitions[state][action] -> next state (state itself when blocked)
      #   robot, shelter             -> state indices (nil when absent)
      def components(lines)
        grid = lines.map(&:chars)
        height = grid.length
        width = grid.first.length
        seen = Array.new(height) { Array.new(width, false) }
        result = []

        height.times do |r|
          width.times do |c|
            next if seen[r][c] || grid[r][c] == WALL

            cells = []
            queue = [[r, c]]
            seen[r][c] = true
            head = 0

            while head < queue.length
              cr, cc = queue[head]
              head += 1
              cells << [cr, cc]

              DIRECTIONS.each do |dr, dc|
                nr = cr + dr
                nc = cc + dc
                next unless nr.between?(0, height - 1) && nc.between?(0, width - 1)
                next if seen[nr][nc] || grid[nr][nc] == WALL

                seen[nr][nc] = true
                queue << [nr, nc]
              end
            end

            index = {}
            cells.each_with_index { |(cr, cc), i| index[[cr, cc]] = i }

            transitions = cells.map do |cr, cc|
              DIRECTIONS.map do |dr, dc|
                index.fetch([cr + dr, cc + dc], index[[cr, cc]])
              end
            end

            result << {
              size: cells.length,
              transitions: transitions,
              robot: cells.index { |pr, pc| grid[pr][pc] == ROBOT },
              shelter: cells.index { |pr, pc| grid[pr][pc] == SHELTER }
            }
          end
        end

        result
      end

      def single_robot_distance(component)
        return 0 if component[:robot] == component[:shelter]

        dist = Array.new(component[:size], -1)
        dist[component[:robot]] = 0
        queue = [component[:robot]]
        head = 0

        while head < queue.length
          state = queue[head]
          head += 1
          return dist[state] if state == component[:shelter]

          DIRECTIONS.each_index do |action|
            nxt = component[:transitions][state][action]
            next if dist[nxt] != -1

            dist[nxt] = dist[state] + 1
            queue << nxt
          end
        end

        raise ArgumentError, "robot cannot reach its shelter"
      end

      # For every pair of components, exact remaining instructions for that
      # pair, indexed by [state_i + state_j * size_i].
      def build_pair_pattern_databases(comps)
        predecessors = comps.map { |component| predecessors_for(component) }
        pdbs = []

        comps.each_index do |i|
          (i + 1...comps.length).each do |j|
            size_i = comps[i][:size]
            size_j = comps[j][:size]
            total = size_i * size_j
            dist = Array.new(total, INF)
            goal = comps[i][:shelter] + comps[j][:shelter] * size_i
            dist[goal] = 0
            queue = [goal]
            head = 0

            while head < queue.length
              state = queue[head]
              head += 1
              next_distance = dist[state] + 1
              state_i = state % size_i
              state_j = (state / size_i) % size_j

              DIRECTIONS.each_index do |action|
                predecessors[i][action][state_i].each do |previous_i|
                  predecessors[j][action][state_j].each do |previous_j|
                    previous = previous_i + previous_j * size_i
                    next if dist[previous] != INF

                    dist[previous] = next_distance
                    queue << previous
                  end
                end
              end
            end

            pdbs << [i, j, size_i, dist]
          end
        end

        pdbs
      end

      # predecessors[action][state] lists every state that moves into `state`
      # when `action` is broadcast.
      def predecessors_for(component)
        size = component[:size]
        predecessors = Array.new(DIRECTIONS.length) { Array.new(size) { [] } }

        size.times do |state|
          DIRECTIONS.each_index do |action|
            nxt = component[:transitions][state][action]
            predecessors[action][nxt] << state
          end
        end

        predecessors
      end

      def astar_broadcast(comps, places, pdbs)
        n = comps.length
        start = 0
        goal = 0
        comps.each_with_index do |component, i|
          start += component[:robot] * places[i]
          goal += component[:shelter] * places[i]
        end

        return 0 if start == goal

        start_digits = comps.each_index.map { |i| (start / places[i]) % comps[i][:size] }
        heap = MinHeap.new
        heap.push([pair_heuristic(start_digits, pdbs), 0, start])

        best = { start => 0 }
        solution = nil
        until heap.empty?
          _f, g, state = heap.pop
          next unless best[state] == g

          if state == goal
            solution = g
            break
          end

          digits = Array.new(n) { |i| (state / places[i]) % comps[i][:size] }

          DIRECTIONS.each_index do |action|
            next_state = 0
            next_digits = Array.new(n)

            n.times do |i|
              digit = comps[i][:transitions][digits[i]][action]
              next_digits[i] = digit
              next_state += digit * places[i]
            end

            next_g = g + 1
            previous = best[next_state]
            next if previous && previous <= next_g

            h = pair_heuristic(next_digits, pdbs)
            next if h >= INF

            best[next_state] = next_g
            heap.push([next_g + h, next_g, next_state])
          end
        end

        raise ArgumentError, "robots cannot all reach shelters" unless solution

        solution
      end

      def pair_heuristic(digits, pdbs)
        best = 0

        pdbs.each do |(i, j, size_i, dist)|
          value = dist[digits[i] + digits[j] * size_i]
          return INF if value >= INF

          best = value if value > best
        end

        best
      end

      # Minimal binary heap for [f, g, state]; on equal f prefer larger g so
      # the search dives towards the goal.
      class MinHeap
        def initialize
          @items = []
        end

        def empty? = @items.empty?

        def push(item)
          @items << item
          index = @items.length - 1
          while index.positive?
            parent = (index - 1) / 2
            break unless before?(@items[index], @items[parent])

            @items[index], @items[parent] = @items[parent], @items[index]
            index = parent
          end
        end

        def pop
          return nil if @items.empty?

          top = @items[0]
          last = @items.pop
          unless @items.empty?
            @items[0] = last
            index = 0
            loop do
              left = 2 * index + 1
              right = left + 1
              smallest = index

              smallest = left if left < @items.length && before?(@items[left], @items[smallest])
              smallest = right if right < @items.length && before?(@items[right], @items[smallest])
              break if smallest == index

              @items[index], @items[smallest] = @items[smallest], @items[index]
              index = smallest
            end
          end

          top
        end

        private

        def before?(first, second)
          return true if first[0] < second[0]
          return false if first[0] > second[0]

          first[1] > second[1]
        end
      end
    end
  end
end
