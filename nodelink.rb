#!/usr/bin/ruby
require 'rubygems'
require 'pp'
require 'optparse'

### Commandline parsing # {{{
debug = false
ARGV.options { |opt|
  opt.summary_indent = ' ' * 2
  opt.banner = "Usage:\n#{opt.summary_indent}#{File.basename($0)} [options] [FILENAME]\n"
  opt.on("Options:")
  opt.on("--help", "-h", "This text") { puts opt; exit }
  opt.on("--verbose", "-v", "Verbose calculation of graph") { debug = true }
  opt.on("Example:\n#{opt.summary_indent}#{File.basename($0)} organisation.xml")
  opt.parse!
}
if ARGV.length == 0 || !File.exists?(ARGV[0])
  puts ARGV.options
  puts "File #{ARGV[0]} not found!"
  exit
end
fname = ARGV[0]
oname = fname.gsub(/\.xml$/,'.nodelink.svg') # }}} 

if debug
   `xsltproc #{File.expand_path(File.dirname(__FILE__) + '/nodelink_orga.xsl')} #{fname} | dot -Tsvg > #{oname}`
else  
   `xsltproc #{File.expand_path(File.dirname(__FILE__) + '/nodelink_orga.xsl')} #{fname} | dot -Tsvg > #{oname} 2>/dev/null`
end
