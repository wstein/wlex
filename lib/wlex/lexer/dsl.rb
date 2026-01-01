# frozen_string_literal: true

require_relative 'rule_dsl'

module WLex
  class Lexer
    # Lexer DSL
    module DSL
      # Extend lexer class with DSL methods
      #
      # @api private
      def self.included(klass)
        klass.extend(ClassMethods)
      end

      # Class methods for a lexer
      #
      # @api private
      module ClassMethods
        # Set dsl for lexer
        #
        # @api private
        def inherited(klass)
          super

          klass.instance_variable_set('@dsl', nil)
        end

        # Return the rule DSL used by Lexer
        #
        # @api private
        def dsl
          @dsl ||= RuleDSL.new
        end

        # Delegate calls to RuleDSL
        #
        # @api private
        def method_missing(name, *args, &block)
          if dsl.respond_to?(name)
            dsl.public_send(name, *args, &block)
          else
            super
          end
        end

        def respond_to_missing?(name, include_private = false)
          dsl.respond_to?(name) || super
        end
      end
    end
  end
end
