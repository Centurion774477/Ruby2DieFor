# frozen_string_literal: true

require 'ruby2d'
require 'yaml'

require_relative 'ruby2diefor/cacher'
require_relative 'ruby2diefor/component'
require_relative 'ruby2diefor/counter'
require_relative 'ruby2diefor/focus'
require_relative 'ruby2diefor/interrogator'
require_relative 'ruby2diefor/logger'
require_relative 'ruby2diefor/prompter'
require_relative 'ruby2diefor/testshapes'
require_relative 'ruby2diefor/textbox'
require_relative 'ruby2diefor/yesorno'

# An extension of the Ruby2D library that's 2 die for.
module Ruby2DieFor
  module_function

  # Remember to add this line to get these methods:
  # using Ruby2DieFor
  refine Object do
    # Check if self touched the given object.
    # For example,
    #   player.touched? spike
    # Returns true if the player
    def touched?(other)
      x < other.x + other.width && other.x < x + width &&
        y < other.y + other.height && other.y < y + height
    end

    alias_method :overlaps_with?, :touched?
    alias_method :touches?, :touched?

    # Game development has a lot of math, and the lessthan/greaterthan symbols suck -
    # use these instead.
    # Note that these won't freak out if you pass in nil as other — it will just return false.

    # TODO: consider adding type coercion — "1" will throw, but it doesn't have to be that way.

    def less_than?(other)
      raise ArgumentError, 'Detta är inte ett nummer.' unless other.respond_to?(:<)

      self < other || false
    end

    def less_than_or_equal_to?(other)
      raise ArgumentError, 'Detta är inte ett nummer.' unless other.respond_to?(:<)

      self <= other || false
    end

    def greater_than?(other)
      raise ArgumentError, 'Detta är inte ett nummer.' unless other.respond_to?(:>)

      self > other || false
    end

    def greater_than_or_equal_to?(other)
      raise ArgumentError, 'Detta är inte ett nummer.' unless other.respond_to?(:>)

      self >= other || false
    end
  end

  # Get the refinements
  using self

  # The only_left_and_right argument will make it so the user can only move left and right and jump, like a platformer.
  def implement_player_controller(player, speed, only_left_and_right: false)
    on_game_key :key_held do |event|
      case event.key
      when 'up', 'w'    then player.y -= speed unless only_left_and_right
      when 'down', 's'  then player.y += speed unless only_left_and_right
      when 'left', 'a'  then player.x -= speed
      when 'right', 'd' then player.x += speed
      else next
      end
    end
  end

  #   implement :player_controller, for_player: player
  # Scaffold a player controller (WASD, arrow keys, shift to sprint, jump, etc.) for the given player.
  # TODO: add jumping and sprinting.
  #   Also add an except: keyword argument to omit any of those features.
  def implement(type, for_object: nil, with_speed_increment: 5)
    case type
    when :player_controller then implement_player_controller(for_object, with_speed_increment)
    when :two_d_player_controller then implement_player_controller(for_object, with_speed_increment, only_left_and_right: true)
    else raise ArgumentError, "Unknown type: #{type}"
    end
  end

  # This is essentially private; you shouldn't use it, but I'm not going to stop you.
  def random_location(object)
    object.x = rand(Window.width - object.size)
    object.y = rand(Window.height - object.size)
  end

  # Move an object to a new location.
  # You can use this to beautifully move an object to a random location without touching the dreaded rand method:
  #   relocate player, to: :random_location
  # Or, you can be more specific, providing an x and a y:
  #   relocate player, x: 96, y: 420
  #
  # You can also omit either x or y, in which the missing value becomes randomized:
  #   relocate player, x: 96
  # In this scenario, the y value will be randomized.
  #
  # If you want the object to not touch another, pass in not_touching:
  #   relocate gem, to: :random_location, not_touching: player
  def relocate(object, to: nil, x: nil, y: nil, not_touching: nil)
    if to == :random_location
      random_location object
      return if not_touching.nil?

      random_location object while object.overlaps_with? not_touching
      return
    end

    object.x = x || rand(Window.width - object.size)
    object.y = y || rand(Window.height - object.size)
  end

  # A prettier alternative to a full 'on' listener with a 'if event.key?' check
  # when_user_presses :g do ... end
  # As opposed to:
  # on :key_down do |event|
  #   if event.key?('g')
  #     ...
  #   end
  # end
  # This can also handle multiple keys:
  # when_user_presses %i[c k y] do
  #   ...
  # end
  # With this, if the user presses c, k, or y, the block will be ran.
  def when_user_presses(key, &block)
    raise ArgumentError, 'You need to pass in a block.' unless block_given?

    on :key_down do |event|
      if key.respond_to?(:include?)
        block.call if key.include?(event.key)
      elsif event.key?(key.to_s)
        block.call
      end
    end
  end

  # The same thing as when_user_presses, but creating a :key_held listener instead of a :key_down
  def when_user_holds_down(key, &block)
    raise ArgumentError, 'You need to pass in a block.' unless block_given?

    on :key_held do |event|
      block.call if event.key == key
    end
  end

  # A prettier way to check if a value is less than or equal to zero:
  #   out_of gas
  #   out_of lives
  def out_of(value)
    value <= 0
  end

  # Technically attached to the Focus module,
  # but it would be ugly to nest it under it.
  # This is a smarter version of `on` insofar as it automatically handles focus for you.
  def on_game_key(type, &block)
    Window.on(type) do |event|
      block.call(event) unless Focus.taken?
    end
  end

  # Just like the Counter class, but for non-integer values — mainly strings, although booleans can also be used.
  # Instead of tracking a number — like a goal count or something — you pin a value, such as a string or boolean.
  # To change the value pinned, use the pin method, or, the prettier alias, change_value_to:
  #   pin = Pin.new to_pin: :country, start_value: 'Sverige'
  #   pin.change_value_to 'Denmark'
  class Pin < Ruby2D::Text
    def initialize(to_pin:, start_value: nil, **style)
      @tracking = to_pin.capitalize
      @pin = "#{@tracking}: #{start_value || '___'}"
      super(@pin, **style)
    end

    def pin(value)
      self.content = "#{@tracking}: #{value}"
    end

    alias change_value_to pin
  end

  # A somewhat opinionated Button.
  # The main thing this gives you is automatic hover and press coloring,
  # because nobody should be bothered to write forty characters.
  class Button2DieFor < Ruby2D::Button
    def initialize(x: 0, y: 0, label: 'Button', hover_color: :auto, pressed_color: :auto, **style)
      super(
        x: x, y: y,
        label: label, hover_color: hover_color,
        pressed_color: pressed_color, **style
      )
    end
  end

  # An AudioFolder is a directory containing audio files, such as .wav files.
  # For example,
  #   shrieks/
  #     shriek.wav
  #     enemy_shriek.wav
  #
  #   folder = AudioFolder.new 'shrieks'
  # Then you can call:
  #   folder.shriek
  #   folder.enemy_shriek
  # These will just return Ruby2D::Audio objects, but you can also play/pause directly:
  #   folder.play :shriek
  #   folder.pause :enemy_shriek
  class AudioFolder
    AUDIO_EXTENSIONS = %w[.wav .mp3 .ogg].freeze

    def initialize(location)
      @cache = {}
      @paths = {}

      Dir.children(location).each do |file|
        extension = File.extname(file)
        next unless AUDIO_EXTENSIONS.include? extension.downcase

        name = File.basename(file, extension).to_sym
        @paths[name] = File.join location, file

        define_singleton_method(name) { self[name] } unless respond_to?(name, true)
      end
    end

    def [](name)
      key = name.to_sym
      @cache[key] = Ruby2D::Audio.new(@paths.fetch(key)) if @cache[key].nil?

      @cache[key]
    end

    def play(name, loop: false)
      audio = self[name]
      audio.loop = loop
      audio.play
    end

    def pause(name)
      self[name].pause
    end

    def resume(name)
      self[name].resume
    end
  end
end

# Temporary test stuff
if __FILE__ == $PROGRAM_NAME
  # The user should probably get all of this autoloaded
  extend Ruby2DieFor
  extend Ruby2DieFor::TestShapes
  extend Ruby2DieFor::Logger
  using Ruby2DieFor

  player = Ruby2DieFor::TestShapes.test_square
  implement :two_d_player_controller, for_object: player

  show
end
