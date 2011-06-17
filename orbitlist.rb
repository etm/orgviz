#!/usr/bin/ruby
require 'rubygems'
require 'pp'
require 'xml/smart'
require 'optparse'
require File.expand_path(File.dirname(__FILE__) + '/lib/utils')
require File.expand_path(File.dirname(__FILE__) + '/lib/node')
require File.expand_path(File.dirname(__FILE__) + '/lib/svg')
require File.expand_path(File.dirname(__FILE__) + '/lib/worker')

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
fname = ARGV[0] # }}}

### GraphWorker
gw = GraphWorker.new(fname, "/o:organisation/o:units/o:unit", "/o:organisation/o:users/o:user", :opacity => 1.0)
gw.rank_long!
puts gw.debug if debug

### Rechteckbreite, x breite, y positionen
textgap = 3
maxx    = 0
ly      = []
y       = 5
xgap    = 10
ygap    = 5
lineheight   = SVG::height_of('Text')
maxtextwidth = 0

gw.nodes.each do |n|
	maxx = maxx + xgap
	ly << y
	y = y + lineheight + ygap
	maxtextwidth = (n.twidth + textgap) if maxtextwidth < n.twidth 
  if n.users > 0 && gw.maxusers > 0
    n.opacity = n.users * (n.opacity / gw.maxusers)
  else  
    n.opacity = 0
  end
end

### Zeichnen
s = SVG.new
s.add_radialGradient("gradgray_radial", 'white', 'black')

s.add_css '.ou', <<-end
  fill: #729fcf;
	stroke: #204a87;
	stroke-width:1.5;
end
s.add_css 'text', <<-end
	font-size:10px;
	font-style:normal;
	font-variant:normal;
	font-weight:normal;
	font-stretch:normal;
	line-height:100%;
	letter-spacing:0px;
	word-spacing:0px;
	writing-mode:lr-tb;
	text-anchor:start;
	fill:#000000;
	fill-opacity:1;
	stroke:none;
	font-family:Arial;
end
s.add_css '.btext', <<-end
	fill: #ffffff;
	stroke: #ffffff;
	stroke-opacity: 1;
	stroke-width: 1.5;
end
s.add_css '.text', <<-end
	fill: #000000;
	stroke: #000000;
	stroke-opacity: 1;
	stroke-width: 0.5;
end

s.add_css '.left', <<-end
	text-align: end;
	text-anchor: end;
end
s.add_css '.right', <<-end
	text-align: start;
	text-anchor: start;
end

s.add_css '.center', <<-end
	text-align: center;
end

s.add_css '.orbit', <<-end
	fill: none;
	stroke: black;
	stroke-width:1;
	stroke-opacity:0.1;
end
s.add_css '.ouconnect', <<-end
	fill:none;
	stroke: #204a87;
	stroke-width:1;
end
s.add_css '.user', <<-end
  fill: url(#gradgray_radial);
	stroke: #000000;
	stroke-width:1;
end
s.add_css '.number', <<-end
  font-size:5px;
	font-style:normal;
	font-variant:normal;
	font-weight:bold;
	font-stretch:normal;
	line-height:100%;
	letter-spacing:0px;
	word-spacing:0px;
	writing-mode:lr-tb;
	text-anchor:start;
	fill:#00000;
	fill-opacity:1;
	stroke:none;
	font-family:Arial;
end
s.add_css '.numbernormal', <<-end
  text-anchor:middle;
  text-align:center;
end
s.add_css '.numberglow', <<-end
	stroke: #ffffff;
	stroke-opacity: 1;
	stroke-width: 1;
  text-anchor:middle;
  text-align:center;
end

gw.nodes.each_with_index do |n,ind|
	textposy = ly[ind] + lineheight - lineheight * 0.3

	s.add_rectangle(maxx,ly[ind],n.opacity,maxtextwidth,lineheight,'ou')
  
  s.add_user(maxx+maxtextwidth,ly[ind],n.users,'user','number','numbernormal','numberglow')
	
	s.add_text(maxx+textgap, textposy, :cls => 'center' + ' btext') do
		n.id
	end
	
	s.add_text(maxx+textgap, textposy, :cls => 'center') do
		n.id
	end
end

orbits = []
gw.nodes.each do |n|
	n.parents.each do |p|
		i1, i2 = [gw.nodes.index(n), gw.nodes.index(p)].sort{|a,b|b<=>a}
		orb = (gw.nodes.index(p) > gw.nodes.index(n) ? gw.nodes.index(p) - gw.nodes.index(n) : gw.nodes.index(n) - gw.nodes.index(p))
		orbits << [orb,i1,i2]
	end
end

ocount = 2
orbits.sort{|a,b|a[0]<=>b[0]}.each do |o|
	if o[0] == 1 
		s.add_rectorbit(maxx,ly[o[1]],maxx,ly[o[2]],o[0]*5+5,lineheight,maxtextwidth,'ouconnect')
	else
		s.add_rectorbit(maxx,ly[o[1]],maxx,ly[o[2]],o[0]+ocount*5+5,lineheight,maxtextwidth,'ouconnect')
		ocount += 1
	end
end
  
File.open('orbitlist.svg','w'){|f|f.write s.dump}
