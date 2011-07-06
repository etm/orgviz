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
gw = GraphWorker.new(fname, "/o:organisation/o:units/o:unit|/o:organisation/o:roles/o:role", "/o:organisation/o:users/o:user", :opacity => 1.0, :ly =>0, :lx =>0, :ry =>0, :rx =>0)
gw.rank_long!
puts gw.debug if debug

### Rechteckbreite, x breite, y positionen
textgap = 3
lmaxx  = 0
rmaxx  = 0
ly       = 5
ry       = 5
xgap    = 10
ygap    = 5
connectgap  = 30
lineheight   = SVG::height_of('Text')
maxtextwidth = 0

gw.nodes.each do |n|
  if n.type == :unit
    lmaxx = lmaxx + xgap
    ly = ly + lineheight + ygap
    n.ly =ly
  elsif n.type == :role
    rmaxx = rmaxx + connectgap
    ry = ry + lineheight + ygap
    n.ry =ry
  end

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

s.add_js <<-end
  function mymousover(nid){
  }
end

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
  font-weight:bold;
  stroke-opacity: 1;
  stroke-width: 1.5;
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
  stroke: #777676;
  stroke-width:1;
end
s.add_css '.user', <<-end
  fill: url(#gradgray_radial);
  stroke: #000000;
  stroke-width:1;
end
s.add_css '.userunit', <<-end
  fill:#ffffff;
  stroke: #204a87;
  stroke-width:1;
end
s.add_css '.userrole', <<-end
  fill:#ffffff;
  stroke: #5c3566;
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
# fill:#ffffff;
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
 stroke: #000000;
 stroke-opacity: 1;
 stroke-width: 3;
 text-anchor:middle;
 text-align:center;
end



def draw_node(s,x,y,lineheight,maxtextwidth,textgap,n,position,nid)
  textposy = y + lineheight - lineheight * 0.3
  s.add_group(nid,:onmouseover=>'mymousover(self)') do
    s.add_rectangle(x,y,n.opacity,maxtextwidth,lineheight,n.type)
    if position == "left"
      s.add_user(x+maxtextwidth,y,n.users,'userunit','number','numbernormal','numberglow')
      #s.add_user(x+maxtextwidth,y,n.users,'user','number','numbernormal','numberglow')
      textgap = 3
    elsif position == "right"
      s.add_user(x,y,n.users,'userrole','number','numbernormal','numberglow')
      #s.add_user(x,y,n.users,'user','number','numbernormal','numberglow')
      textgap = 8 #0.5* user symbol width + textgap
    end
    s.add_text(x+textgap, textposy, :cls => 'btext') do
      n.id
    end
    s.add_text(x+textgap, textposy,:cls => 'labeltext') do
      n.id
    end
  end  
end

userintensity = {}
maxuserintensity = 0
maxtextwidth = maxtextwidth+5
gw.users.each do |u|
  u.relations.each do |r|
    x1 = lmaxx+maxtextwidth
    y1 = r.unit.ly + 0.5*lineheight
    x2 = rmaxx+lmaxx
    y2 = r.role.ry + 0.5*lineheight
    userintensity["#{r.unit.id}--#{r.role.id}"] ||= [0,x1,y1,x2,y2]
    userintensity["#{r.unit.id}--#{r.role.id}"][0] += 1
    maxuserintensity = userintensity["#{r.unit.id}--#{r.role.id}"][0] if userintensity["#{r.unit.id}--#{r.role.id}"][0] > maxuserintensity
  end
end 

userintensity.each do |key,ui|
  opacity = 2.9 / maxuserintensity * ui[0]
  s.add_path("M #{ui[1]} #{ui[2]} L #{ui[3]} #{ui[4]}", "relation", "stroke-width: #{opacity}")
end

orbits = []
unodes = 0
rnodes = 0
gw.nodes.each do |n|
  if n.type == :unit
    unodes += 1
    n.lx=lmaxx
    connectx=n.lx
    position="left"
    draw_node(s,n.lx,n.ly,lineheight,maxtextwidth,textgap,n,position,"u#{unodes}")
  elsif n.type == :role
    rnodes += 1
    n.rx=rmaxx+lmaxx
    connectx=n.rx+maxtextwidth 
    position="right"
    draw_node(s,n.rx,n.ry,lineheight,maxtextwidth,textgap,n,position,"r#{rnodes}")
  end    
  n.parents.each do |p|
    if position == "left"
      i1, i2 = [n.ly, p.ly].sort{|a,b|b<=>a}
    elsif position == "right"
      i1, i2 = [n.ry, p.ry].sort{|a,b|b<=>a}
    end
    orb = (gw.nodes.index(p) > gw.nodes.index(n) ? gw.nodes.index(p) - gw.nodes.index(n) : gw.nodes.index(n) - gw.nodes.index(p))
    orbits << [orb,i1,i2,"#{n.type}connect",position,connectx]
  end
 end
 
locount  = 2
rocount  = 2
orbits.sort{|a,b|a[0]<=>b[0]}.each do |o|

  if o[0] == 1 
    s.add_rectorbit(o[5],o[1],o[5],o[2],o[0]*5+5,lineheight,o[3],o[4])
  elsif o[0] != 1 && o[4] == "left"
    s.add_rectorbit(o[5],o[1],o[5],o[2],o[0]+locount*5+5,lineheight,o[3],o[4])
    locount += 1
  elsif o[0] != 1 && o[4] == "right"
    s.add_rectorbit(o[5],o[1],o[5],o[2],o[0]+rocount*5+5,lineheight,o[3],o[4])
    rocount += 1
  end
end

File.open('orbitlist.svg','w'){|f|f.write s.dump}
