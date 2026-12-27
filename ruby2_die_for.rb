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

  # Move an object to a new location.
  # You can use this to beautifully move an object to a random location:
  #   relocate player, to: :random_location
  # Or, you can be more specific, providing an x and a y:
  #   relocate player, x: 96, y: 420
  # You can also omit either x or y, in which the missing value becomes randomized:
  #   relocate player, x: 96
  # In this scenario, the y value will be randomized.
  def relocate(object, to: nil, x: nil, y: nil)
    if to == :random_location
      object.x = rand(Window.width - object.size)
      object.y = rand(Window.height - object.size)
      return
    end

    # Allow the user to omit either an x or y and have it become a random value
    x ||= rand(Window.width - object.size)
    y ||= rand(Window.height - object.size)

    object.x = x if x
    object.y = y if y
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

    # TODO: this; clear the terminal
    def clear
      puts "\e[H\e[2J"
    end

    alias clear_screen clear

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
    #   player.touched? spike
    # Returns true if the player
    def touched?(object)
      contains?(object.x, object.y)
    end

    alias_method :overlaps_with?, :touched?
  end
end

extend Ruby2DieFor
extend Ruby2DieFor::Logger
using Ruby2DieFor

player = Square.new(x: 100, y: 100, size: 50, color: 'red')

implement :player_controller, for_player: player

Ruby2DieFor::Counter.new(to_track: :score)

enemy = Circle.new(x: 200, y: 200, radius: 50, color: 'blue')

relocate player, x: 20, y: 20

on :key_down do |event|
  if event.key?('t')
    log "Window height: #{Window.height}"
    log "Window width: #{Window.width}"

    log "Player x: #{player.x}"
    log "Player y: #{player.y}"
  end

  clear if event.key?('c')
end

show
