# frozen_string_literal: true

# WLex builds on the original 2015 Lex implementation by Piotr Murach (piotrmurach.com/lex).

# Backward compatibility shim; prefer `require "wlex"`.
require_relative "wlex"

Lex = WLex unless defined?(Lex)
