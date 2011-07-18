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
gw = GraphWorker.new(fname, "/o:organisation/o:units/o:unit|/o:organisation/o:roles/o:role", "/o:organisation/o:subjects/o:subject", :radius => 5, :angle => 0, :text_x => 0, :text_y => 0, :text_cls => nil, :shortid => '')
gw.rank_long!
puts gw.debug if debug

### Umfang des Kreises, Position der Knoten
textgap = 3
circumference = 0
maxnoderadius = 0
maxtextwidth = 0
maxradius = 25.0
orbitgap = 5
nodegap = 10
lineheight   = SVG::height_of('Text') + textgap

### calculate maximum unit and role size and thus the necessary circumference of the circle
unodes = rnodes = 0
gw.nodes.each do |n|
  if n.type == :unit
    unodes += 1
    n.shortid = "u#{unodes}"
  elsif n.type == :role
    rnodes += 1
    n.shortid = "r#{rnodes}"
  end
  if n.numsubjects > 0 && gw.maxsubjects > 0
    n.radius = n.radius + n.numsubjects * (maxradius / gw.maxsubjects)
  end
  circumference += (n.radius * 2) + nodegap
  maxnoderadius = n.radius if maxnoderadius < n.radius
  maxtextwidth = n.twidth if maxtextwidth < n.twidth
end
radius = circumference / 2 / Math::PI

### calculate angles for the units and roles
asum = 0
gw.nodes.each do |n|
  nodediameter = n.radius * 2 + nodegap
  half_share_of_circle = (360 * (nodediameter / (circumference / 100.0) / 100.0)) / 2
  n.angle = asum + half_share_of_circle
  asum = n.angle + half_share_of_circle
end

### calculate orbits and their maximum extent
orbits = []; ucount = rcount = 2
gw.nodes.each do |n|
  n.parents.each do |p|
    a1, a2 = [n.angle, p.angle].sort{|a,b|b<=>a}
    orb = (gw.nodes.index(p) > gw.nodes.index(n) ? gw.nodes.index(p) - gw.nodes.index(n) : gw.nodes.index(n) - gw.nodes.index(p))
    orbits << [orb,a1,a2,n.type]
  end
end
orbits = orbits.sort{|a,b|a[0]<=>b[0]}
orbits.each do |o|
  if o[0] == 1
    o[4] = maxnoderadius+orbitgap
  elsif o[0] > 1 && o[3] == :unit
    o[4] = maxnoderadius+ucount*orbitgap
    ucount += 1
  elsif o[0] > 1 && o[3] == :role
    o[4] = maxnoderadius+rcount*orbitgap
    rcount += 1
  end
end

### set default center according to maximum orbit
center_x = radius + maxnoderadius + [ rcount * orbitgap, ucount * orbitgap ].max
center_y = radius + maxnoderadius + [ rcount * orbitgap, ucount * orbitgap ].max

### calculate all text positions 
shiftx = shifty = 0
gw.nodes.each do |n|
  n.text_x,n.text_y = SVG::circle_point(center_x,center_y,radius + n.radius,n.angle)
  if n.angle >= 0 && n.angle < 45
    n.text_cls = 'right'; n.text_x += textgap; n.text_y += textgap
  elsif n.angle >= 45 && n.angle < 90
    n.text_cls = 'right'; n.text_x += textgap; n.text_y -= textgap
  elsif n.angle >= 90 && n.angle < 135
    n.text_cls = 'left'; n.text_x -= textgap; n.text_y -= textgap
  elsif n.angle >= 135 && n.angle < 180
    n.text_cls = 'left'; n.text_x -= textgap; n.text_y += textgap
  elsif n.angle >= 180 && n.angle < 225
    n.text_cls = 'left'; n.text_x -= textgap; n.text_y += n.theight / 2
  elsif n.angle >= 225 && n.angle < 270
    n.text_cls = 'left'; n.text_x -= textgap; n.text_y += n.theight
  elsif n.angle >= 270 && n.angle < 315
    n.text_cls = 'right'; n.text_x += textgap; n.text_y += n.theight
  elsif n.angle >= 315 && n.angle < 360
    n.text_cls = 'right'; n.text_x += textgap; n.text_y += n.theight / 2
  end

  ### shift center if text is not visible
  if (n.text_x - n.twidth) < orbitgap && (orbitgap - (n.text_x - n.twidth)) > shiftx
    shiftx = orbitgap - (n.text_x - n.twidth)
  end
  if (n.text_y - n.theight) < orbitgap && (orbitgap - (n.text_y - n.theight)) > shifty
    shiftx = orbitgap - (n.text_y - n.theight)
  end
end

### adjust text positions and center with necessary shift
gw.nodes.each do |n|
  n.text_x += shiftx
  n.text_y += shifty
end
center_x += shiftx
center_y += shifty

### Draw
s = SVG.new

s.add_js <<-end
  function relationstoggle() {
    $.each($('.relation' ),function(a,b){
      $(b).toggleClass('inactive')
    });
  }  
  function subjectnumberstoggle() {
    $.each($('.subjecticon.number tspan.normal'),function(a,b){
      $(b).toggleClass('inactive')
    });
  }  
  function s_relationstoggle(nid) {
    relationstoggle();
    subjectnumberstoggle();
    
    $($(nid) + '.subjecticon.labeltext tspan.normal').toggleClass('highlight');
      
    $.each($('.relation.' + $(nid).attr('id')),function(a,b){
      $(b).attr('class').match(/(u\\d+) (r\\d+)/);
      u = RegExp.$1;
      r = RegExp.$2;
      $(b).toggleClass('subjecthighlight');
      $.each($('#' + u + ' .subjecticon'),function(c,d){
        $(d).toggleClass('subjecthighlight');
      });
      $.each($('#' + r + ' .subjecticon'),function(c,d){
        $(d).toggleClass('subjecthighlight');
      });  
    });  
  }

  function ur_relationstoggle(nid){
    relationstoggle();
    $.each($('.relation.' + $(nid).attr('id')),function(a,b){
      $(b).toggleClass('relation'+$(nid).attr('class'));
    });  
  }
end

s.add_css '.unit', <<-end
  fill: #729fcf;
  stroke: #204a87;
  stroke-width:1.5;
  cursor: pointer;
end
s.add_css '.role', <<-end
  fill: #ad7fa8;
  stroke: #5c3566;
  stroke-width:1.5;
  cursor: pointer;
end
s.add_css '.subject', <<-end
  cursor: pointer;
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
s.add_css '.subjecticon.labeltext', <<-end
  font-size:10px;
  font-style:normal;
  font-variant:normal;
  font-weight:bold;
  font-stretch:normal;
  line-height:100%;
  letter-spacing:0px;
  word-spacing:0px;
  writing-mode:lr-tb;
  text-anchor:start;
  fill-opacity:1;
  font-family:Arial;
end
s.add_css '.subjecticon.labeltext .normal', <<-end
  fill:#000000;
  stroke:none;
end
s.add_css '.subjecticon.labeltext .highlight', <<-end
  fill: #a40000;
  stroke:none;
end
s.add_css '.highlight', <<-end
  stroke:#a40000;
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
s.add_css '.subjectdefault', <<-end
  fill:#ffffff;
  stroke: #000000;
  stroke-width:1;
end
s.add_css '.relation', <<-end
  fill:none;
  stroke: #777676;
  stroke-width:1;
end
s.add_css '.relation.inactive', <<-end
  stroke-opacity: 0.2;
end
s.add_css '.relation.relationrole', <<-end
  stroke-opacity: 1;
  stroke: #5c3566;
end
s.add_css '.relation.relationunit', <<-end
  stroke-opacity: 1;
  stroke: #204a87;
end
s.add_css '.subject .subjecticon', <<-end
  fill:#ffffff;
  stroke: #a40000;
  stroke-width:1;
end
s.add_css '.subjecticon.subjecthighlight', <<-end
  stroke: #a40000;
end
s.add_css '.subjecticon.number', <<-end
  font-size:7px;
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
s.add_css '.subjecticon.number .normal', <<-end
  text-anchor:middle;
  text-align:center;
end
s.add_css '.subjecticon.number .inactive', <<-end
  fill-opacity:0;
end

orbits.each do |o|
  s.add_orbit(center_x,center_y,o[1],o[2],radius,o[4],"#{o[3]}connect")
end

subjectintensity = {}
maxsubjectintensity = 0
subjectlabely=[ rcount * orbitgap, ucount * orbitgap ].max
gw.subjects.each do |u|
  s.add_group(u.id,:class=>'subject',:onmouseover=>'s_relationstoggle(this)',:onmouseout=>'s_relationstoggle(this)') do
    subjectheadradius = 1.5
    x,y = s.add_subject_icon(center_x+radius + maxnoderadius + [ rcount * orbitgap, ucount * orbitgap ].max+30,subjectlabely-0.5*lineheight+subjectheadradius,'subjecticon',subjectheadradius)
    s.add_text(x, y, :cls => 'subjecticon' + ' ' + 'labeltext') do
        s.add_tspan(:x => x+textgap, :y => y , :cls => 'normal') {u.shortid}
        
    end
  end
  subjectlabely = subjectlabely + lineheight - textgap
  u.relations.each do |r|
    x1,y1 = SVG::circle_point(center_x,center_y,radius,r.unit.angle)
    x2,y2 = SVG::circle_point(center_x,center_y,radius,r.role.angle)
    subjectintensity["#{r.unit.shortid}--#{r.role.shortid}"] ||= [0,[r.unit.shortid,r.role.shortid],x1,y1,x2,y2]
    subjectintensity["#{r.unit.shortid}--#{r.role.shortid}"][0] += 1
    subjectintensity["#{r.unit.shortid}--#{r.role.shortid}"][1] << u.id
    maxsubjectintensity = subjectintensity["#{r.unit.shortid}--#{r.role.shortid}"][0] if subjectintensity["#{r.unit.shortid}--#{r.role.shortid}"][0] > maxsubjectintensity
  end
end  
subjectintensity.each do |key,ui|
  opacity = 2.9 / maxsubjectintensity * ui[0]
  s.add_path("M #{ui[2]} #{ui[3]} Q #{center_x} #{center_y} #{ui[4]} #{ui[5]}", "relation #{ui[1].join(' ')}")
  s.add_css ".relation.#{ui[1].join('.')}", <<-end
    stroke-width: #{opacity};
  end
  ### insert this late to overide the dynamically created classes for the relations
  s.add_css ".relation.subjecthighlight.#{ui[1].join('.')}", <<-end
    stroke-opacity:1;
    stroke-width:1;
    stroke: #a40000;
  end
end  

gw.nodes.each do |n|
  x,y = SVG::circle_point(center_x,center_y,radius,n.angle)

  s.add_group(n.shortid,:class=>n.type,:onmouseover=>'ur_relationstoggle(this)',:onmouseout=>'ur_relationstoggle(this)') do
    s.add_circle x, y, n.radius, n.type
    s.add_text(x, y, :cls => 'subjecticon' + ' ' + 'number') do
      s.add_tspan(:x => x, :y => y + n.theight * 0.2, :cls => 'normal') { n.numsubjects }
    end  
  end
  s.add_text n.text_x, n.text_y, :cls => n.text_cls + ' btext' do
    n.id
  end
  s.add_text n.text_x, n.text_y, :cls => n.text_cls + ' labeltext' do
    n.id
  end
end

File.open('orbitflower.svg','w'){|f|f.write s.dump}
