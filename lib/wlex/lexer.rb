# frozen_string_literal: true

require 'forwardable'
require 'strscan'

require_relative 'lexer/dsl'
require_relative 'linter'
require_relative 'logger'

module WLex
  # An abstract lexer that doesn't provide any lexing rules.
  #
  # @api public
  class Lexer
    extend Forwardable
    include DSL

    attr_reader :input,
                :logger,
                :debug,
                :current_state,
                :current_line

    def_delegators :@dsl,
                   :lex_tokens,
                   :state_info,
                   :state_re,
                   :state_names,
                   :state_ignore,
                   :state_error,
                   :state_lexemes

    def initialize(options = {}, &block)
      rewind

      @logger           = WLex::Logger.new
      @linter           = WLex::Linter.new
      @debug            = options[:debug]
      @dsl              = self.class.dsl

      @dsl.instance_eval(&block) if block
      @linter.lint(self)
    end

    # Tokenizes input and returns all tokens
    #
    # @param [String] input
    #
    # @return [Enumerator]
    #   the tokens found
    #
    # @api public
    def lex(input, &block)
      @input = input

      return enum_for(:lex, input) unless block_given?

      if debug
        logger.info "lex: tokens   = #{@dsl.lex_tokens}"
        logger.info "lex: states   = #{@dsl.state_info}"
        logger.info "lex: ignore   = #{@dsl.state_ignore}"
        logger.info "lex: error    = #{@dsl.state_error}"
      end

      stream_tokens(input, &block)
    end

    # Advances through input and streams tokens
    #
    # @param [String] input
    #
    # @yield [WLex::Token]
    #
    # @api public
    def stream_tokens(input, &block)
      scanner = StringScanner.new(input)
      until scanner.eos?
        token = process_next_token(scanner)
        next unless token

        logger.info "lex: #{token}" if debug
        block.call(token)
      end
    end

    # Processes next token from scanner
    #
    # @param [StringScanner] scanner
    #
    # @return [WLex::Token, nil]
    #
    # @api private
    def process_next_token(scanner)
      return nil if ignore_current_char?(scanner, scanner.peek(1))

      log_lexeme_names if debug
      longest_token = find_longest_match(scanner)
      current_char = scanner.peek(1)
      if longest_token
        process_matched_token(scanner, longest_token, current_char)
      else
        process_unmatched_token(scanner, current_char)
      end
    end

    # Checks if current character should be ignored
    #
    # @param [StringScanner] scanner
    # @param [String] current_char
    #
    # @return [Boolean]
    #
    # @api private
    def ignore_current_char?(scanner, current_char)
      return false unless @dsl.state_ignore[current_state].include?(current_char)

      scanner.pos += current_char.size
      @char_pos_in_line += current_char.size
      true
    end

    # Logs lexeme names for current state
    #
    # @api private
    def log_lexeme_names
      logger.info "lex: [#{current_state}]: lexemes = #{@dsl.state_lexemes[current_state].map(&:name)}"
    end

    # Finds the longest matching lexeme
    #
    # @param [StringScanner] scanner
    #
    # @return [WLex::Lexeme, nil]
    #
    # @api private
    def find_longest_match(scanner)
      longest_token = nil
      @dsl.state_lexemes[current_state].each do |lexeme|
        match = lexeme.match(scanner)
        next if match.nil?

        longest_token = match if longest_token.nil?
        next if longest_token.value.length >= match.value.length

        longest_token = match
      end
      longest_token
    end

    # Processes a successfully matched token
    #
    # @param [StringScanner] scanner
    # @param [WLex::Lexeme] longest_token
    # @param [String] current_char
    #
    # @return [WLex::Token, nil]
    #
    # @api private
    def process_matched_token(scanner, longest_token, current_char)
      move_by = longest_token.value.length
      if longest_token.action
        new_token = longest_token.action.call(self, longest_token)
        return skip_and_return_nil(scanner, move_by, longest_token.name) if new_token.nil? || !new_token.is_a?(Token)
      end
      update_position_and_advance(scanner, longest_token, current_char, move_by)
      longest_token
    end

    # Skips matched token and returns nil
    #
    # @param [StringScanner] scanner
    # @param [Integer] move_by
    # @param [Symbol] token_name
    #
    # @return [nil]
    #
    # @api private
    def skip_and_return_nil(scanner, move_by, token_name)
      scanner.pos += move_by
      @char_pos_in_line += move_by unless token_name == :newline
      nil
    end

    # Updates position tracking and advances scanner
    #
    # @param [StringScanner] scanner
    # @param [WLex::Lexeme] longest_token
    # @param [String] current_char
    # @param [Integer] move_by
    #
    # @api private
    def update_position_and_advance(scanner, longest_token, current_char, move_by)
      start_char_pos_in_token = @char_pos_in_line + current_char.size
      longest_token.update_line(current_line, start_char_pos_in_token)
      advance_column(move_by)
      scanner.pos += move_by
    end

    # Processes unmatched token (error handling)
    #
    # @param [StringScanner] scanner
    # @param [String] current_char
    #
    # @return [WLex::Token, nil]
    #
    # @api private
    def process_unmatched_token(scanner, current_char)
      return handle_error_token(scanner, current_char) if @dsl.state_error[current_state]

      complain("Illegal character `#{current_char}`")
      nil
    end

    # Handles an error token
    #
    # @param [StringScanner] scanner
    # @param [String] current_char
    #
    # @return [WLex::Token, nil]
    #
    # @api private
    def handle_error_token(scanner, current_char)
      token = Token.new(:error, current_char)
      start_char_pos_in_token = @char_pos_in_line + current_char.size
      token.update_line(current_line, start_char_pos_in_token)
      new_token = @dsl.state_error[current_state].call(self, token)
      advance_column(current_char.length)
      scanner.pos += current_char.length

      return nil unless new_token.is_a?(Token) || !new_token.nil?

      new_token
    end

    # Switches the state
    #
    # @param [Symbol] state
    #   the name of the state
    #
    # @api public
    def begin(state)
      complain("Undefined state: #{state}") unless @dsl.state_info.key?(state)
      @current_state = state
    end

    # Enter new state and save old one on stack
    #
    # @param [Symbol] state
    #   the name of the state
    #
    # @api public
    def push_state(state)
      @state_stack << @current_state
      self.begin(state)
    end

    # Restore previous state
    #
    # @param [Symbol] state
    #   the name of the state
    #
    # @api public
    def pop_state
      self.begin(@state_stack.pop)
    end

    # Skip ahead characters
    #
    # @param [Integer] num
    #   the number of characters to skip
    #
    # @api public
    def skip(num)
      @current_pos += num
    end

    def advance_line(value)
      @current_line += value
      @char_pos_in_line = 0
    end

    def advance_column(value)
      @char_pos_in_line += value
    end

    # Reset the internal state of the lexer
    # @api public
    def rewind
      @current_line     = 1
      @current_pos      = 1 # Position in input
      @char_pos_in_line = 0
      @current_state    = :initial
      @state_stack      = []
    end

    private

    # @api private
    def complain(*args)
      raise LexerError, *args
    end
  end
end
