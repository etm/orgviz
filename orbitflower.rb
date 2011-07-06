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
gw = GraphWorker.new(fname, "/o:organisation/o:units/o:unit|/o:organisation/o:roles/o:role", "/o:organisation/o:users/o:user", :radius => 5, :angle => 0)
gw.rank_long!
puts gw.debug if debug

### Umfang des Kreises, Position der Knoten
textgap = 3
textheight = SVG::height_of('Text')

nodegap = 10
circumference = 0
maxnoderadius = 0
maxtextwidth = 0
maxradius = 25
gw.nodes.each do |n|
  if n.users > 0 && gw.maxusers > 0
    n.radius = n.radius + n.users * (maxradius / gw.maxusers)
  end
  circumference += (n.radius * 2) + nodegap
  maxnoderadius = n.radius if maxnoderadius < n.radius
  maxtextwidth = n.twidth if maxtextwidth < n.twidth
end
radius = circumference / 2 / Math::PI

asum = 0
gw.nodes.each do |n|
  nodediameter = n.radius * 2 + nodegap
  half_share_of_circle = (360 * (nodediameter / (circumference / 100.0) / 100.0)) / 2
  n.angle = asum + half_share_of_circle
  asum = n.angle + half_share_of_circle
end
center_y = radius + maxnoderadius + maxtextwidth + nodegap + 100
center_x = radius + maxnoderadius + maxtextwidth + nodegap + 100

### Zeichnen
s = SVG.new

s.add_css '.unit', <<-end
  fill: #729fcf;
  stroke: #204a87;
  stroke-width:1.5;
end
s.add_css '.role', <<-end
  fill: #ad7fa8;
  stroke: #5c3566;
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
s.add_css '.labeltext', <<-end
  font-weight:bold;
end
s.add_css '.btext', <<-end
  fill: #ffffff;
  stroke: #ffffff;
  stroke-opacity: 1;
  stroke-width: 2.5;
end
s.add_css '.left', <<-end
  text-align: end;
  text-anchor: end
end
s.add_css '.right', <<-end
  text-align: start;
  text-anchor: start
end
s.add_css '.planet', <<-end
  fill: #ffffff;
  stroke: black;
  stroke-opacity:0.5;
end
s.add_css '.orbit', <<-end
  fill: none;
  stroke: black;
  stroke-width:1;
  stroke-opacity:0.1;
end
s.add_css '.unitconnect', <<-end
  fill:none;
  stroke: #204a87;
  stroke-width:1;
end
s.add_css '.roleconnect', <<-end
  fill:none;
  stroke: #5c3566;
  stroke-width:1;
end
s.add_css '.relation', <<-end
  fill:none;
  stroke: #777676;
  stroke-width:1;
end
s.add_css '.number', <<-end
  font-size:8px;
  font-style:normal;
  font-variant:normal;
  font-weight:bold;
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

### Peter meint dieser weg, weil sonst sieht man nicht welche innerhalb verbunden sind
# s.add_circle center_x,center_y,radius,'planet'

orbits = []
gw.nodes.each do |n|
  n.parents.each do |p|
    a1, a2 = [n.angle, p.angle].sort{|a,b|b<=>a}
    orb = (gw.nodes.index(p) > gw.nodes.index(n) ? gw.nodes.index(p) - gw.nodes.index(n) : gw.nodes.index(n) - gw.nodes.index(p))
    orbits << [orb,a1,a2,"#{n.type}connect"]
  end
end

ocount = 2
orbits.sort{|a,b|a[0]<=>b[0]}.each do |o|
  if o[0] == 1
    s.add_orbit(center_x,center_y,o[1],o[2],radius,maxnoderadius+o[0]*5+5,o[3])
  else
    s.add_orbit(center_x,center_y,o[1],o[2],radius,maxnoderadius+ocount*5+5,o[3])
    ocount += 1
  end
end

userintensity = {}
maxuserintensity = 0
gw.users.each do |u|
  u.relations.each do |r|
    x1,y1 = SVG::circle_point(center_x,center_y,radius,r.unit.angle)
    x2,y2 = SVG::circle_point(center_x,center_y,radius,r.role.angle)
    userintensity["#{r.unit.id}--#{r.role.id}"] ||= [0,x1,y1,x2,y2]
    userintensity["#{r.unit.id}--#{r.role.id}"][0] += 1
    maxuserintensity = userintensity["#{r.unit.id}--#{r.role.id}"][0] if userintensity["#{r.unit.id}--#{r.role.id}"][0] > maxuserintensity
  end
end  

userintensity.each do |key,ui|
  opacity = 2.9 / maxuserintensity * ui[0]
  s.add_path("M #{ui[1]} #{ui[2]} C #{center_x-10}, #{center_y-10} #{center_x-10}, #{center_y-10} #{ui[3]}, #{ui[4]}", "relation", "stroke-width: #{opacity}")
  #s.add_path("M #{ui[1]} #{ui[2]} Q #{center_x} #{center_y} #{ui[3]} #{ui[4]}", "relation", "stroke-width: #{opacity}")
end  

gw.nodes.each do |n|
  x,y = SVG::circle_point(center_x,center_y,radius,n.angle)
  s.add_circle x, y, n.radius, n.type

  s.add_text(x, y, :cls => 'number') do
    s.add_tspan(:x => x, :y => y + textheight * 0.2, :cls => 'numberglow') { n.users }
    s.add_tspan(:x => x, :y => y + textheight * 0.2, :cls => 'numbernormal') { n.users }
  end  

  cls = ''
  textrot = 0
  x,y = SVG::circle_point(center_x,center_y,radius + n.radius,n.angle)
  if n.angle >= 0 && n.angle < 45
    cls = 'right'; x += textgap; y += textgap
    textrot = -n.angle
  elsif n.angle >= 45 && n.angle < 90
    cls = 'right'; x += textgap; y -= textgap
    textrot = -n.angle
  elsif n.angle >= 90 && n.angle < 135
    cls = 'left'; x -= textgap; y -= textgap
    textrot = 180-n.angle
  elsif n.angle >= 135 && n.angle < 180
    cls = 'left'; x -= textgap; y += textgap
    textrot = 180-n.angle
  elsif n.angle >= 180 && n.angle < 225
    cls = 'left'; x -= textgap; y += textheight / 2
    textrot = 180-n.angle
  elsif n.angle >= 225 && n.angle < 270
    cls = 'left'; x -= textgap; y += textheight
    textrot = 180-n.angle
  elsif n.angle >= 270 && n.angle < 315
    cls = 'right'; x += textgap; y += textheight
    textrot = -n.angle
  elsif n.angle >= 315 && n.angle < 360
    cls = 'right'; x += textgap; y += textheight / 2
    textrot = -n.angle
  end
  s.add_text x, y, :cls => cls + ' btext' do
    n.id
  end
  s.add_text x, y, :cls => cls + ' labeltext' do
    n.id
  end

  #s.add_text x, y, :cls => cls, :transform => "rotate(#{textrot} #{x} #{y})" do
  #  n.id
  #end
end

File.open('orbitflower.svg','w'){|f|f.write s.dump}
