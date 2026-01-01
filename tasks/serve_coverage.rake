# frozen_string_literal: true

require 'webrick'
require 'rbconfig'

namespace :coverage do
  desc 'Serve the coverage HTML output (default: coverage/ on port 4000). Set PORT, COVERAGE_DIR, and OPEN=true to open the browser.'
  task :serve do
    dir = ENV.fetch('COVERAGE_DIR', 'coverage')
    port = Integer(ENV.fetch('PORT', '4000'))
    open_browser = ENV['OPEN'] == 'true'

    unless Dir.exist?(dir)
      abort "Coverage directory '#{dir}' doesn't exist. Run `rake coverage` first."
    end

    server = WEBrick::HTTPServer.new(
      Port: port,
      DocumentRoot: File.expand_path(dir),
      BindAddress: '127.0.0.1',
      Logger: WEBrick::Log.new(IO::NULL),
      AccessLog: []
    )

    trap('INT') { server.shutdown }
    trap('TERM') { server.shutdown }

    url = "http://127.0.0.1:#{port}/"
    puts "Serving #{dir} at #{url} - press CTRL-C to stop"

    if open_browser
      host_os = RbConfig::CONFIG['host_os']
      if host_os =~ /mswin|mingw|cygwin/
        system("start #{url}")
      elsif host_os =~ /darwin/
        system("open #{url}")
      else
        system("xdg-open #{url}")
      end
    end

    server.start
  end
end
