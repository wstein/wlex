# frozen_string_literal: true

require_relative '../lexeme'
require_relative '../logger'
require_relative '../state'

module WLex
  class Lexer
    # Rules DSL used internally by {Lexer}
    #
    # @api private
    class RuleDSL
      attr_reader :lex_tokens,
                  :state_info,
                  :state_re,
                  :state_names,
                  :state_ignore,
                  :state_error,
                  :state_lexemes,
                  :logger

      # @api private
      def initialize
        @state_info    = { initial: :inclusive }
        @state_ignore  = { initial: '' } # Ignored characters for each state
        @state_error   = {} # Error conditions for each state
        @state_re      = Hash.new { |hash, name| hash[name] = {} } # Regexes for each state
        @state_names   = {} # Symbol names for each state
        @state_lexemes = Hash.new { |hash, name| hash[name] = State.new(name) }
        @lex_tokens    = [] # List of valid tokens
        @logger        = WLex::Logger.new
      end

      # Add tokens to lexer
      #
      # @api public
      def tokens(*value)
        @lex_tokens = value
      end

      # Add states to lexer
      #
      # @api public
      def states(value)
        @state_info.merge!(value)
      end

      # Specify lexing rule
      #
      # @param [Symbol] name
      #   the rule name
      #
      # @param [Regex] pattern
      #   the regex pattern
      #
      # @api public
      # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
      def rule(name, pattern, &action)
        state_names, token_name = *extract_state_token(name)
        if token_name =~ /^[[:upper:]]*$/ && !@lex_tokens.include?(token_name)
          complain("Rule '#{name}' defined for " \
                   "an unspecified token #{token_name}")
        end
        state_names.each do |state_name|
          state = @state_lexemes[state_name]
          state << Lexeme.new(token_name, pattern, &action)
        end
        update_inclusive_states
        state_names.each do |state_name|
          complain("Rule '#{name}' redefined.") if @state_re[state_name].key?(token_name)
          @state_re[state_name][token_name] = pattern
        end
      end
      # rubocop:enable Metrics/AbcSize, Metrics/MethodLength

      # Define ignore condition for a state
      #
      # @param [Symbol] states
      #   the optional state names
      #
      # @param [String] value
      #   the characters to ignore
      #
      # @api public
      # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
      def ignore(states, value = (not_set = true))
        if not_set
          value = states
          state_names = [:initial]
        else
          state_names = states.to_s.split('_').map(&:to_sym)
        end
        logger.error("Ignore rule '#{value}' has to be defined with a string") unless value.is_a?(String)
        state_names.each do |state_name|
          @state_ignore[state_name] = value
        end
        @state_info.each do |state_name, state_type|
          next unless state_name != :initial && state_type == :inclusive

          @state_ignore[state_name] = @state_ignore[:initial] unless @state_ignore.key?(state_name)
        end
      end
      # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity

      # Define error condition for a state
      #
      # @api public
      def error(states = :initial, &action)
        state_names = states.to_s.split('_').map(&:to_sym)
        state_names.each do |state_name|
          @state_error[state_name] = action
        end
        @state_info.each do |state_name, state_type|
          next unless state_name != :initial && state_type == :inclusive

          @state_error[state_name] = @state_error[:initial] unless @state_error.key?(state_name)
        end
      end

      private

      # For inclusive states copy over initial state rules
      #
      # @api private
      def update_inclusive_states
        @state_info.each do |state_name, state_type|
          if state_name != :initial && state_type == :inclusive
            initial_state = @state_lexemes[:initial]
            @state_lexemes[state_name].update(initial_state.lexemes)
          end
        end
      end

      # Extract tuple of state names and token name
      #
      # @param [Symbol] name
      #   the rule name
      #
      # @return [Array[Symbol], Symbol]
      #   returns tuples [states, token]
      #
      # @api private
      # rubocop:disable Metrics/MethodLength
      def extract_state_token(name)
        parts = name.to_s.split('_')
        state_i = 0
        parts.each_with_index do |part, i|
          unless @state_info.keys.include?(part.to_sym)
            state_i = i
            break
          end
        end
        states = if state_i.positive?
                   parts[0...state_i].map(&:to_sym)
                 else
                   [:initial]
                 end
        token_name = parts[state_i..-1].join('_').to_sym
        [states, token_name]
      end
      # rubocop:enable Metrics/MethodLength

      # @api private
      def complain(*args)
        raise LexerError, *args
      end
    end
  end
end
