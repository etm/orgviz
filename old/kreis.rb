class SVG # {{{
  def initialize
    @res = ''
    @css = ''
    @svg = DATA.read
  end
  def add_css(name,content)
    @css << " " * 6 << name << " {\n" << content.gsub(/^\s*/, ' ' * 8) << " " * 6 << "}\n"
  end

  def dump
    (@svg % [@css,nil,nil,@res]).gsub(/\n+/,"\n")
  end  

  def add_path(cls,d)
    @res << "  <path class='#{cls}' d=\"#{d.is_a?(Array) ? d.join(' ') : d}\"/>\n"
  end
  def add_circle(cls,cx,cy,radius)
    @res << "  <circle class='#{cls}' cx=\"#{cx}\" cy=\"#{cy}\" r=\"#{radius}\"/>\n"
  end

  def self.circle_line_from(cx, cy, r, angle)
    ["M", cx, cy, "L"] + self::circle_point(cx, cy, r, angle)
  end
  def self.circle_point(cx, cy, r, angle)
    x1 = cx + r * Math.cos(self::degrees_to_rad(angle))
    y1 = cy - r * Math.sin(self::degrees_to_rad(angle))
    [x1, y1]
  end
  def self.degrees_to_rad(d)
    d * Math::PI / 180
  end 
end # }}}

s = SVG.new
s.add_css '.black', <<-SIMONE
  fill: none;
  stroke: black;
  stroke-width:2;
SIMONE
s.add_circle 'black',100,100,50
s.add_path 'black',SVG::circle_line_from(100,100,50,45)
0.step(360-1,45) do |angle|
  x,y = SVG::circle_point(100,100,50,angle)
  s.add_circle 'black', x, y, rand(10)+10
end

puts s.dump
File.open('kreis.svg','w'){|f|f.write s.dump}

__END__
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg xmlns:svg="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns="http://www.w3.org/2000/svg" version="1.1">
  <defs>
    <style type="text/css"><![CDATA[
%s
    ]]></style>
    <script type="text/javascript"><![CDATA[
%s
    ]]></script>
%s
  </defs>
%s
</svg>
