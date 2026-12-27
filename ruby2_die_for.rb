# frozen_string_literal: true

require 'ruby2d'

# An extension of the ruby2D library that's 2 die for.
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

    def dump(object, pretty: false)
      if pretty
        puts JSON.pretty_generate(object)
      else
        puts object.inspect
      end
    end

    private

    def timestamp
      Time.now.strftime('%H:%M:%S')
    end
  end

  # A custom class for keeping score.
  # Note that inasmuch as this is a Counter, you should only use it to track integers.
  # Example:
  #   Counter.new(to_track: :score)
  # You'll get a new piece of text reading:
  #   Score: 0
  class Counter < Ruby2D::Text
    def initialize(to_track:)
      @tracking = to_track.capitalize
      @value    = 0

      full_text = "#{@tracking}: #{@value}"
      super(full_text)
    end

    # Log (using Logger) the value to the console.
    def log
      Logger.log "#{@label} is now #{@label.value}"
    end

    # Increment the value by one, or, by another increment.
    #   bump(10) # Bump the counter by 10.
    def bump(increment = 1)
      @value += increment
      self.content = "#{@tracking}: #{@value}"
    end

    # Drop the value all the way back to zero; reset the counter.
    def reset
      @value = 0
      self.content = "#{@tracking}: #{@value}"
    end

    # Drop the value by one, or another increment, like with bump.
    def drop(increment = 1)
      return if @value.zero?

      @value -= increment
      self.content = "#{@tracking}: #{@value}"
    end

    # Change the value to a new value —
    # best for huge changes as opposed to using drop or bump a million times.
    def change_value_to(new_value)
      @value = new_value
      self.content = "#{@tracking}: #{@value}"
    end
  end

  # Remember to add this line to get this method:
  # using Ruby2DieFor
  refine Object do
    # Check if self touched object
    # For example:
    #   player.touched(spike)
    # Returns true if the player
    def touched?(object)
      # I have no clue how to check if object is a Ruby2D object;
      # let's just flip the check.
      return if object.is_a?(String)
      return if object.is_a?(Array)
      return if object.is_a?(Hash)
      return if object.is_a?(Numeric)

      # object.x.between?(x, x + width) && object.y.between?(y, y + height)

      return unless object.respond_to?(:x) && object.respond_to?(:y)

      contains?(object.x, object.y)
    end
  end
end

extend Ruby2DieFor
extend Ruby2DieFor::Logger
using Ruby2DieFor

player = Square.new(x: 100, y: 100, size: 50, color: 'red')

implement :player_controller, for_player: player

Ruby2DieFor::Counter.new(to_track: :score)

enemy = Circle.new(x: 200, y: 200, radius: 50, color: 'blue')


update do
  # puts player.touched? enemy
end


show
