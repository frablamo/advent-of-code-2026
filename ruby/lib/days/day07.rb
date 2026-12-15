module Aoc
  module Days
    # Day 7 - Lava Flows.
    #
    # Every instruction is a linear equation between named locations:
    #
    #   A is at x,y             A         = (x, y)
    #   B is dx,dy from A       B - A     = (dx, dy)
    #   Z is between A and B    2Z - A - B = (0, 0)
    #
    # Part 1 follows the definitions forward to the SHOVEL. Part 2 asks for
    # X, which may only appear as a dependency of other locations and can sit
    # in a cycle of mutually dependent instructions, so both parts are solved
    # by elimination over the whole system.
    class Day07 < Puzzle
      def self.day = 7

      AT = /\A([A-Z]+) is at (-?\d+),(-?\d+)\z/
      FROM = /\A([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)\z/
      BETWEEN = /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\z/

      def part1(input)
        expression = locate(pivots(input), "SHOVEL")
        coordinates(expression)
      end

      def part2(input)
        expression = locate(pivots(input), "X")
        coordinates(expression)
      end

      private

      # Part 1 and part 2 solve the same instruction sheet; keep the result.
      def pivots(input)
        @solutions ||= {}
        @solutions[input] ||= solve(input)
      end

      # Each equation is { terms: { name => coefficient }, x:, y: }.
      def equations(input)
        input.lines.map(&:strip).reject(&:empty?).map do |line|
          case line
          when AT
            name, x, y = Regexp.last_match.captures
            { terms: { name => 1r }, x: x.to_r, y: y.to_r }
          when FROM
            name, dx, dy, origin = Regexp.last_match.captures
            { terms: { name => 1r, origin => -1r }, x: dx.to_r, y: dy.to_r }
          when BETWEEN
            name, a, b = Regexp.last_match.captures
            { terms: { name => 2r, a => -1r, b => -1r }, x: 0r, y: 0r }
          else
            raise ArgumentError, "cannot parse instruction: #{line}"
          end
        end
      end

      # Reduced pivot rows: name => { terms: { other => coefficient }, x:, y: }.
      # Every pivot row expresses its pivot in terms of locations that never
      # became pivots, so expanding a location is a single substitution.
      def solve(input)
        pivots = {}

        equations(input).each do |row|
          eliminate(row, pivots)

          if row[:terms].empty?
            unless row[:x].zero? && row[:y].zero?
              raise ArgumentError, "conflicting location instructions"
            end

            next
          end

          name = row[:terms].first[0]
          normalise!(row, name)
          substitute_earlier_rows!(pivots, name, row)
          pivots[name] = row
        end

        pivots
      end

      # Remove every known pivot from a row by substituting its definition.
      def eliminate(row, pivots)
        pivots.each do |name, pivot|
          coefficient = row[:terms][name]
          next unless coefficient

          row[:terms].delete(name)
          pivot[:terms].each do |variable, value|
            next if variable == name

            add_term(row[:terms], variable, -coefficient * value)
          end
          row[:x] -= coefficient * pivot[:x]
          row[:y] -= coefficient * pivot[:y]
        end
      end

      # Scale a row so that the coefficient of `name` is 1.
      def normalise!(row, name)
        coefficient = row[:terms].fetch(name)
        return if coefficient == 1

        row[:terms].each_key { |variable| row[:terms][variable] /= coefficient }
        row[:x] /= coefficient
        row[:y] /= coefficient
      end

      # Remove a newly chosen pivot from the rows solved earlier, keeping
      # every stored row free of all pivot variables.
      def substitute_earlier_rows!(pivots, name, pivot)
        pivots.each_value do |known|
          coefficient = known[:terms][name]
          next unless coefficient

          known[:terms].delete(name)
          pivot[:terms].each do |variable, value|
            next if variable == name

            add_term(known[:terms], variable, -coefficient * value)
          end
          known[:x] -= coefficient * pivot[:x]
          known[:y] -= coefficient * pivot[:y]
        end
      end

      def add_term(terms, variable, value)
        coefficient = (terms[variable] || 0) + value
        if coefficient.zero?
          terms.delete(variable)
        else
          terms[variable] = coefficient
        end
      end

      # Coordinates of a named location as an equation in free variables.
      # Free variables are those no instruction pinned down.
      def locate(pivots, name, cache = {})
        return cache[name] if cache.key?(name)

        pivot = pivots[name]
        return (cache[name] = { terms: { name => 1r }, x: 0r, y: 0r }) unless pivot

        result = { terms: {}, x: pivot[:x], y: pivot[:y] }
        pivot[:terms].each do |variable, coefficient|
          next if variable == name

          expression = locate(pivots, variable, cache)
          result[:x] -= coefficient * expression[:x]
          result[:y] -= coefficient * expression[:y]
          expression[:terms].each do |free, value|
            add_term(result[:terms], free, -coefficient * value)
          end
        end

        cache[name] = result
      end

      # Coordinates as "x,y", or nil when the location is not pinned down
      # (for example X on the part 1 sample, where it never appears).
      def coordinates(expression)
        return nil unless expression[:terms].empty?

        "#{format_number(expression[:x])},#{format_number(expression[:y])}"
      end

      def format_number(value)
        value.denominator == 1 ? value.to_i.to_s : value.to_f.to_s
      end
    end
  end
end
