# frozen_string_literal: true

require_relative 'token'

module WLex
  # Represents token definition
  class Lexeme
    attr_reader :name, :pattern, :action

    def initialize(name, pattern, &action)
      @name    = name
      @pattern = pattern
      @action  = action
    end

    def match(scanner)
      match = scanner.check(pattern)
      return Token.new(name, match.to_s, &action) if match

      match
    end

    # @api public
    def ==(other)
      @name == other.name
    end
  end
end
