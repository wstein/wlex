# frozen_string_literal: true

module WLex
  # A class responsible for checking lexer definitions
  #
  # @api public
  class Linter
    IDENTIFIER_RE = /^[a-zA-Z0-9]+$/.freeze

    # Failure raised by +complain+
    Failure = Class.new(StandardError)

    # Run linting of lexer
    #
    # @param [WLex::Lexer]
    #
    # @raise [WLex::Linter::Failure]
    #
    # @api public
    def lint(lexer)
      validate_tokens(lexer)
      validate_states(lexer)
      validate_rules(lexer)
    end

    private

    # Check if token has valid name
    #
    # @param [Symbol,String] value
    #   token to check
    #
    # @return [Boolean]
    #
    # @api private
    def identifier?(value)
      value =~ IDENTIFIER_RE
    end

    # Validate provided tokens
    #
    # @api private
    def validate_tokens(lexer)
      complain('No token list defined') if lexer.lex_tokens.empty?
      complain('Tokens must be a list or enumerable') unless lexer.lex_tokens.respond_to?(:to_ary)

      terminals = []
      lexer.lex_tokens.each do |token|
        complain("Bad token name `#{token}`") unless identifier?(token)
        complain("Token `#{token}` already defined") if terminals.include?(token)
        terminals << token
      end
    end

    # Validate provided state names
    #
    # @api private
    # rubocop:disable Metrics/MethodLength
    def validate_states(lexer)
      complain('States must be defined as a hash') unless lexer.state_info.respond_to?(:each_pair)

      lexer.state_info.each do |state_name, state_type|
        unless %i[inclusive exclusive].include?(state_type)
          complain("State type for state #{state_name} " \
                   'must be :inclusive or :exclusive')
        end

        next unless state_type == :exclusive

        unless lexer.state_error.key?(state_name)
          lexer.logger.warn('No error rule is defined ' \
                            "for exclusive state '#{state_name}'")
        end
        unless lexer.state_ignore.key?(state_name)
          lexer.logger.warn('No ignore rule is defined ' \
                            "for exclusive state '#{state_name}'")
        end
      end
    end
    # rubocop:enable Metrics/MethodLength

    # Validate rules
    #
    # @api private
    def validate_rules(lexer)
      complain('No rules of the form rule(name, pattern) are defined') if lexer.state_re.empty?

      lexer.state_info.each_key do |state_name|
        complain("No rules defined for state '#{state_name}'") unless lexer.state_re.key?(state_name.to_sym)
      end
    end

    # Raise a failure if validation of a lexer fails
    #
    # @raise [WLex::Linter::Failure]
    #
    # @api private
    def complain(*args)
      raise Failure, *args
    end
  end
end
