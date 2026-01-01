# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

ruby '>= 2.5.0'

group :development, :test do
  gem 'cucumber'
  gem 'rake'
  gem 'rspec', '>= 3.0'

  # Linting / style
  gem 'rubocop', '>= 1.0', '< 2.0', require: false
  gem 'rubocop-performance', '>= 1.0', '< 2.0', require: false
  gem 'rubocop-rspec', '>= 2.0', '< 3.0', require: false

  # Language Server (editor integrations)
  gem 'ruby-lsp', '>= 0.0.1', '< 1.0', require: false

  gem 'bundler-audit', '>= 0.8', '< 1.0', require: false
  gem 'coveralls_reborn', '~> 0.24.0'
  gem 'logger'
  gem 'overcommit', '>= 0.60', '< 1.0', require: false
  gem 'reek', '>= 6.0', '< 7.0', require: false
  gem 'simplecov', '~> 0.21.0'
  gem 'webrick'
end

group :metrics do
  gem 'yardstick', '~> 0.9.9'
end
