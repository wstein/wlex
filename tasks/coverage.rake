# frozen_string_literal: true

desc 'Measure code coverage'
task :coverage do
  original = ENV.fetch('COVERAGE', nil)
  ENV['COVERAGE'] = 'true'

  # Run specs
  Rake::Task['spec'].invoke

  # Run cucumber features (will start SimpleCov via features/support/coverage.rb)
  sh 'bundle exec cucumber'

  # Collate coverage results from both suites and run formatters (HTML + Coveralls)
  require 'simplecov'
  require 'coveralls'

  SimpleCov.collate Dir['coverage/*/.resultset.json'] do
    SimpleCov.formatter = SimpleCov::Formatter::MultiFormatter.new([
                                                                     SimpleCov::Formatter::HTMLFormatter,
                                                                     Coveralls::SimpleCov::Formatter
                                                                   ])
  end
ensure
  ENV['COVERAGE'] = original
end
