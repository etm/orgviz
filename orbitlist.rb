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
gw = GraphWorker.new(fname, "/o:organisation/o:units/o:unit|/o:organisation/o:roles/o:role", "/o:organisation/o:users/o:user", :opacity => 1.0, :y =>0, :x =>0, :desc => '')
gw.rank_long!
puts gw.debug if debug

### Rechteckbreite, x breite, y positionen
textgap = 3
bogerl  = 10
posx    = {}
xgap    = 5
ygap    = 5
unity   = ygap
roley   = ygap
connectgap   = 30
lineheight   = SVG::height_of('Text') + textgap
maxtextwidth = 0
usersymbolwidth = 5

unodes = rnodes = 0
gw.nodes.each do |n|
  if n.type == :unit
    unodes += 1
    n.y = unity
    unity += lineheight + ygap
    n.desc = "u#{unodes}"
  elsif n.type == :role
    rnodes += 1
    n.y = roley
    roley += lineheight + ygap
    n.desc = "r#{rnodes}"
  end

  maxtextwidth = (n.twidth + textgap) if maxtextwidth < n.twidth 
  if n.users > 0 && gw.maxusers > 0
    n.opacity = n.users * (n.opacity / gw.maxusers)
  else  
    n.opacity = 0
  end
end
maxtextwidth += 5

### Zeichnen
s = SVG.new

s.add_js <<-end
  function relover(nid){
    $(nid).css('cursor','pointer');
    $.each($('.relation.' ),function(a,b){
      $(b).addClass('relationdeactivate')
    });
    $.each($('.relation.' + $(nid).attr('id')),function(a,b){
      $(b).addClass('relation'+$(nid).attr('class'))
    });  

  }
  function relout(nid){
    $(nid).css('cursor','default');
    $.each($('.relation.' + $(nid).attr('id')),function(a,b){
      $(b).removeClass('relation'+$(nid).attr('class'))
    });  
    $.each($('.relation.' ),function(a,b){
      $(b).removeClass('relationdeactivate')
    });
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
s.add_css '.relationdeactivate', <<-end
  stroke: #dedcdc;
  stroke-width:1;
end
s.add_css '.relationrole', <<-end
  stroke: #5c3566;
end
s.add_css '.relationunit', <<-end
  stroke: #204a87;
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
s.add_css '.userdefault', <<-end
  fill:#ffffff;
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

def draw_node(s,lineheight,maxtextwidth,textgap,usersymbolwidth,n)
  textposy = n.y + lineheight - textgap / 2 - lineheight * 0.2
  s.add_group(n.desc,:class=>n.type,:onmouseover=>'relover(this)',:onmouseout=>'relout(this)') do
    s.add_rectangle(n.x,n.y,n.opacity,maxtextwidth,lineheight,n.type)
    if n.type == :unit
      s.add_user(n.x+maxtextwidth,n.y,n.users,'userunit','number','numbernormal','numberglow')
    elsif n.type == :role
      s.add_user(n.x,n.y,n.users,'userrole','number','numbernormal','numberglow')
      textgap += usersymbolwidth
    end
    s.add_text(n.x + textgap, textposy, :cls => 'btext') do
      n.id
    end
    s.add_text(n.x + textgap, textposy,:cls => 'labeltext') do
      n.id
    end
  end  
end

orbits = []
gw.nodes.each do |n|
  n.parents.each do |p|
    if n.type == :unit
      i1, i2 = [n.y, p.y].sort{|a,b|b<=>a}
    elsif n.type == :role
      i1, i2 = [n.y, p.y].sort{|a,b|b<=>a}
    end
    orb = (gw.nodes.index(p) > gw.nodes.index(n) ? gw.nodes.index(p) - gw.nodes.index(n) : gw.nodes.index(n) - gw.nodes.index(p))
    orbits << [orb,i1,i2,"#{n.type}connect",n.type]
  end
end
orbits = orbits.sort{|a,b|a[0]<=>b[0]}

locount = rocount  = 1
orbits.each do |o|
  if o[0] == 1 
    o[5] = xgap
  elsif o[0] != 1 && o[4] == :unit
    locount += 1
    o[5] = locount*xgap
  elsif o[0] != 1 && o[4] == :role
    rocount += 1
    o[5] = rocount*xgap
  end
end
posx[:unit] = xgap + locount * xgap + bogerl
posx[:role] = xgap + locount * xgap + bogerl + maxtextwidth + connectgap + maxtextwidth

orbits.each do |o|
  s.add_rectorbit(posx[o[4]],o[1],posx[o[4]],o[2],o[5],lineheight,o[3],o[4] == :unit ? :left : :right,bogerl)
end
posx[:role] = posx[:role] - maxtextwidth

userintensity = {}
maxuserintensity = 0
userlabely = ygap + 0.5*lineheight
gw.users.each do |u|
 s.add_group(u.id,:onmouseover=>'relover(this)',:onmouseout=>'relout(this)') do
    scale=0.5
    userhead=3*scale
    s.add_user_icon(posx[:role]+maxtextwidth+rocount*xgap+ bogerl+connectgap,userlabely-0.5*lineheight+userhead,'userdefault',scale)
    s.add_text(posx[:role] + maxtextwidth+rocount*xgap+ bogerl+connectgap+scale*7, userlabely, :cls => '.labeltext') do
        u.id
    end
 end
 userlabely = userlabely +12
  u.relations.each do |r|
    x1 = posx[:unit] + maxtextwidth
    y1 = r.unit.y + 0.5*lineheight
    x2 = posx[:role]
    y2 = r.role.y + 0.5*lineheight
    userintensity["#{r.unit.desc}--#{r.role.desc}"] ||= [0,r.unit.desc,r.role.desc,x1,y1,x2,y2]
    userintensity["#{r.unit.desc}--#{r.role.desc}"][0] += 1
    maxuserintensity = userintensity["#{r.unit.desc}--#{r.role.desc}"][0] if userintensity["#{r.unit.desc}--#{r.role.desc}"][0] > maxuserintensity
  end
end 
userintensity.each do |key,ui|
  opacity = 2.9 / maxuserintensity * ui[0]
  s.add_path("M #{ui[3]} #{ui[4]} L #{ui[5]} #{ui[6]}", "relation #{ui[1]} #{ui[2]}", "stroke-width: #{opacity}")
end

gw.nodes.each do |n|
  n.x = posx[n.type]
  draw_node(s,lineheight,maxtextwidth,textgap,usersymbolwidth,n)
end

File.open('orbitlist.svg','w'){|f|f.write s.dump}
