require 'colorize'
require_relative 'grid'
require_relative 'ui'
require_relative 'player'

class Game
  def initialize
    @board = Grid.new(7,6,[10,10],'⬤')
    @player_1 = Player.new(get_name,get_color)
    @player_2 = Player.new(get_name,get_color)
    @round = 0
  end

  include Ui

  def start
    system('clear')
    hide_cursor
    @board.render
    loop do
      break if win?(turn(@player_1)) || win?(turn(@player_2))
    end
    show_cursor
  end

  private

  def turn(player)
    last_move = player.play(validate(@board.get_mouse_input,player.color),@board.state_arr)
    @board.render
    last_move
  end 
  
  def win?(move)
    check_diagonal(move) ||
    check_row(move) ||
    check_column(move)
  end

  def check_diagonal(move)
    y_axis = move[0]
    x_axis = move[1]
    first_diagonal = []
    second_diagonal = []
    first_diagonal_constant = y_axis - x_axis
    second_diagonal_constant = y_axis + x_axis
    cell = @board.state_arr[y_axis][x_axis]

    @board.state_arr.each_with_index do |row,i|
      row.each_with_index do |curreent_cell,j|
        cell_first_constant = i - j
        cell_second_constant = i + j

        first_diagonal << curreent_cell if cell_first_constant == first_diagonal_constant
        second_diagonal << curreent_cell if cell_second_constant == second_diagonal_constant
      end
    end
    
    check(first_diagonal,cell) || check(second_diagonal,cell)
  end

  def check_row(move)
    y_axis = move[0]
    x_axis = move[1]
    row = @board.state_arr[y_axis]
    cell = row[x_axis]
    
    check(row,cell)
  end

  def check_column(move)
    y_axis = move[0]
    x_axis = move[1]
    column = @board.state_arr.map {|row| row[x_axis]}
    cell = column[y_axis]

    check(column,cell)
  end

  def check(arr,cell)
    first_index = 0
    second_index = 3

    until first_index > arr.length - 4 do 
      slice = arr[first_index..second_index]
      return true if slice.all?(cell)
      first_index += 1
      second_index += 1
    end
  end

  def validate(move,color)
    until empty?(move)
      move = @board.get_mouse_input
    end
    until not_falling?(move)
      move = fall(move,color)
    end
    move
  end

  def empty?(move)
    y_axis = move[0]
    x_axis = move[1]
    cell = @board.state_arr[y_axis][x_axis]
    true if cell[:text] == '⬤'
  end

  def not_falling?(move)
    y_axis = move[0]
    x_axis = move[1]
    return true if y_axis == 5
      
    cell_bellow = @board.state_arr[y_axis + 1][x_axis]
    cell_bellow[:text] != '⬤'
  end

  def fall(move,color)
    y_axis = move[0] 
    x_axis = move[1]
    @board.state_arr[y_axis][x_axis][:text] = '⬤'.colorize(color.to_sym)
    @board.render
    sleep(0.1)
    @board.state_arr[y_axis][x_axis][:text] = '⬤'
    @board.render
    sleep(0.1)
    @board.state_arr[y_axis + 1][x_axis][:text] = '⬤'.colorize(color.to_sym)
    [y_axis + 1,x_axis]
  end

  def hide_cursor
    print "\e[?25l"
  end

  def show_cursor
    print "\e[?25h"
  end
end