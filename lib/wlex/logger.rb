# frozen_string_literal: true

require 'logger'

module WLex
  class Logger
    def initialize(_logger = nil)
      @logger = ::Logger.new($stderr)
    end

    def info(message)
      @logger.info(message)
    end

    def error(message)
      @logger.error(message)
    end

    def warn(message)
      @logger.warn(message)
    end
  end
end
