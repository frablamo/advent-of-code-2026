module Aoc
  module Input
    # Path to a day's input file.
    #
    #   kind: :input  -> inputs/dayNN.txt  (real input, git-ignored)
    #   kind: :sample -> samples/dayNN.txt (example from the statement)
    def self.path(day, kind: :input)
      dir = kind == :input ? "inputs" : "samples"
      File.join(dir, format("day%02d.txt", day))
    end

    # Read a day's input. Line endings are normalised and the trailing
    # newline is removed.
    def self.read(day, kind: :input)
      File.read(path(day, kind: kind)).gsub("\r\n", "\n").sub(/\n+\z/, "")
    end
  end
end
