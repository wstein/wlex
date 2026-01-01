# frozen_string_literal: true

require_relative "wlex/lexer"
require_relative "wlex/version"

module WLex
  # A base class for all Lexer errors
  class Error < StandardError; end

  # Raised when lexing fails
  class LexerError < Error; end
end # WLex
