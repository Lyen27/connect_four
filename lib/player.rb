class Player
  attr_accessor :name, :score, :last_move, :color

  def initialize(name,color)
    @name = name
    @color = color
    @score = 0
  end

  def play(coordinates,arr)
    x_axis = coordinates[1]
    y_axis = coordinates[0]

    arr[y_axis][x_axis][:text] = '⬤'.colorize(@color.to_sym)
    coordinates
  end
end