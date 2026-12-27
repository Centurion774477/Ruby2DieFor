# frozen_string_literal: true

require 'ruby2d'

# An extension of the ruby2D library
module Ruby2DieFor
  #   implement :player_controller, for_player: player
  # Scaffold a player controller (WASD, arrow keys, shift to sprint, jump, etc.) for the given player.
  def implement(type, for_player:, with_speed_increment: 5)
    raise ArgumentError, "unknown player controller type: #{type}" unless type == :player_controller

    player = for_player

    on :key_held do |event|
      case event.key
      when 'up', 'w'    then player.y -= with_speed_increment
      when 'down', 's'  then player.y += with_speed_increment
      when 'left', 'a'  then player.x -= with_speed_increment
      when 'right', 'd' then player.x += with_speed_increment
      when 'space'      then player.y += with_speed_increment
      end
    end
  end

  # Log warnings, notices, cautions, etc.
  module Logger
    # Print a message plus a little timestamp
    def log(message)
      puts "[#{timestamp}] " + message
    end

    private

    def timestamp
      Time.now.strftime('%H:%M:%S')
    end
  end
end

extend Ruby2DieFor
extend Ruby2DieFor::Logger

player = Square.new(x: 100, y: 100, size: 50, color: 'red')

implement :player_controller, for_player: player

log 'Press any key to quit.'

show
