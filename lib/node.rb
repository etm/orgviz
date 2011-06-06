class Node
  attr_reader :rank, :id, :type, :radius, :twidth, :lheight, :lopacity
  attr_accessor :parents, :rank, :order, :angle, :group, :lwidth

  def initialize(id,type)
    @type = type
    @id = id
    @rank = 0
    @parents = []
    @group = 0
    @twidth = SVG::width_of(id)
    ###for circle
    @radius = rand(20) + 5 
    @angle = 0
    ###for list
    @lopacity=1/(rand(10)+0.01)
    @lheight=40;
    
  end

  def to_s
    "<Node:#{self.__id__} #{@id} #{type} #{@parents.inspect}>"
  end
  def inspect
    self.to_s
  end  
end
