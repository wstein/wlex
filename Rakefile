# frozen_string_literal: true

require 'bundler/gem_tasks'

FileList['tasks/**/*.rake'].each(&method(:import))

desc 'Run all specs'
task :ci do
  if ENV['COVERAGE'] == 'true'
    Rake::Task['coverage'].invoke
  else
    Rake::Task['spec'].invoke
  end
end

task default: :spec
