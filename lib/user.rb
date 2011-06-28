require File.expand_path(File.dirname(__FILE__) + '/relation')

class User
  attr_reader :id, :relations

  def initialize(id)
    @id = id
    @relations = []
  end

  def to_s
    "<User:#{self.__id__} #{@id} #{@relations.inspect}>"
  end
  def inspect
    self.to_s
  end
end
