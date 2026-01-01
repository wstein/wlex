# frozen_string_literal: true

if ENV['COVERAGE'] == 'true'
  require 'simplecov'
  require 'coveralls'

  SimpleCov.formatter = SimpleCov::Formatter::MultiFormatter.new([
                                                                   SimpleCov::Formatter::HTMLFormatter,
                                                                   Coveralls::SimpleCov::Formatter
                                                                 ])

  # Separate coverage output for cucumber runs so we can collate later
  SimpleCov.coverage_dir 'coverage/cucumber'

  SimpleCov.start do
    command_name 'cucumber'
    # Enable branch coverage reporting in addition to line coverage
    enable_coverage :branch
    add_filter 'features'
  end
end
