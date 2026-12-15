module Aoc
  module Days
    # Day 11 - Sprawling Warehouse.
    #
    # The software is a straight-line program over one accumulator. Every
    # instruction is one of two affine maps:
    #
    #   acc = acc + X   ->   x -> x + X
    #   acc = X - acc   ->   x -> X - x
    #
    # and an optional condition either runs the map or leaves acc unchanged.
    #
    # Part 1 just executes the program from item number 2026.
    #
    # Part 2 asks how many location IDs produce item number 2026. Running the
    # program backwards, the preimage of a single value under each instruction
    # is a union of integer intervals:
    #
    #   * when the guard is false the instruction does nothing, so the input
    #     is simply the output, restricted to the guard's complement;
    #   * when the guard is true the inverse affine map is applied, then
    #     restricted to the guard's interval.
    #
    # Slopes are always +1 or -1, so these operations are exact on intervals
    # and the answer is the total number of integers in the final preimage.
    class Day11 < Puzzle
      def self.day = 11

      ITEM = 2026

      ADD = /\Aacc = acc \+ (-?\d+)(?: if acc ([<>]) (-?\d+))?\z/
      SUBTRACT = /\Aacc = (-?\d+) - acc(?: if acc ([<>]) (-?\d+))?\z/

      def part1(input)
        acc = ITEM
        parse(input).each { |instruction| acc = execute(instruction, acc) }
        acc
      end

      def part2(input)
        targets = [[ITEM, ITEM]]
        parse(input).reverse_each do |instruction|
          targets = preimage(instruction, targets)
        end
        count_integers(targets)
      end

      private

      # An instruction is { kind:, value:, comparison:, threshold: } where
      # kind is :add or :subtract and comparison is "<", ">" or nil.
      def parse(input)
        input.lines(chomp: true).filter_map do |line|
          next if line.strip.empty?

          if (match = ADD.match(line))
            { kind: :add, value: match[1].to_i, comparison: match[2], threshold: match[3]&.to_i }
          elsif (match = SUBTRACT.match(line))
            { kind: :subtract, value: match[1].to_i, comparison: match[2], threshold: match[3]&.to_i }
          else
            raise ArgumentError, "unrecognised instruction: #{line}"
          end
        end
      end

      # ---- Part 1 -------------------------------------------------------

      def execute(instruction, acc)
        return acc unless condition_holds?(instruction, acc)

        case instruction[:kind]
        when :add then acc + instruction[:value]
        when :subtract then instruction[:value] - acc
        end
      end

      def condition_holds?(instruction, acc)
        comparison = instruction[:comparison]
        return true if comparison.nil?

        threshold = instruction[:threshold]
        comparison == "<" ? acc < threshold : acc > threshold
      end

      # ---- Part 2 -------------------------------------------------------

      # Preimage of the set of outputs under one instruction.
      def preimage(instruction, outputs)
        comparison = instruction[:comparison]
        return inverse_map(instruction, outputs) if comparison.nil?

        guard = guard_interval(comparison, instruction[:threshold])
        ran = intersect(inverse_map(instruction, outputs), guard)
        skipped = intersect(outputs, complement(guard))
        normalize(ran + skipped)
      end

      # Invert the affine part of an instruction, ignoring its guard.
      def inverse_map(instruction, outputs)
        case instruction[:kind]
        when :add
          shift(outputs, -instruction[:value])
        when :subtract
          # y = X - x, hence x = X - y.
          mirror(outputs, instruction[:value])
        end
      end

      # Integer inputs satisfying the guard.
      def guard_interval(comparison, threshold)
        case comparison
        when "<" then [[nil, threshold - 1]]
        when ">" then [[threshold + 1, nil]]
        end
      end

      # ---- Integer interval sets ---------------------------------------
      #
      # A set is a sorted list of disjoint, inclusive [lo, hi] intervals.
      # nil means unbounded: nil as lo is -infinity, nil as hi is +infinity.

      def normalize(intervals)
        sorted = intervals
                 .reject { |lo, hi| lo && hi && lo > hi }
                 .sort_by { |lo, _hi| lo || -Float::INFINITY }

        merged = []
        sorted.each do |lo, hi|
          if merged.empty?
            merged << [lo, hi]
            next
          end

          previous_lo, previous_hi = merged.last
          if previous_hi.nil? || lo.nil? || lo <= previous_hi + 1
            new_hi = previous_hi.nil? || hi.nil? ? nil : [previous_hi, hi].max
            merged[-1] = [previous_lo, new_hi]
          else
            merged << [lo, hi]
          end
        end

        merged
      end

      def complement(intervals)
        result = []
        start = nil

        intervals.each do |lo, hi|
          result << [start, lo - 1] if lo && (start.nil? || start <= lo - 1)
          return normalize(result) if hi.nil?

          start = hi + 1
        end

        result << [start, nil]
        normalize(result)
      end

      def intersect(first, second)
        result = []

        first.each do |first_lo, first_hi|
          second.each do |second_lo, second_hi|
            lo = [first_lo, second_lo].compact.max
            hi = [first_hi, second_hi].compact.min
            result << [lo, hi] if lo.nil? || hi.nil? || lo <= hi
          end
        end

        normalize(result)
      end

      def shift(intervals, delta)
        intervals.map { |lo, hi| [lo && lo + delta, hi && hi + delta] }
      end

      # Map y to X - y. The order of every interval is reversed.
      def mirror(intervals, constant)
        intervals.map do |lo, hi|
          [hi && constant - hi, lo && constant - lo]
        end
      end

      def count_integers(intervals)
        intervals.sum do |lo, hi|
          if lo.nil? || hi.nil?
            raise ArgumentError, "infinitely many location IDs produce the item"
          end

          hi - lo + 1
        end
      end
    end
  end
end
