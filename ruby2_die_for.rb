# frozen_string_literal: true

require 'ruby2d'
require 'yaml'

# An extension of the Ruby2D library that's 2 die for.
module Ruby2DieFor
  #   implement :player_controller, for_player: player
  # Scaffold a player controller (WASD, arrow keys, shift to sprint, jump, etc.) for the given player.
  # TODO: add jumping and sprinting.
  #   Also add an except: keyword argument to omit any of those features.
  def implement(type, for_object: nil, with_speed_increment: 5)
    raise ArgumentError, "unknown controller type: #{type}" unless type == :player_controller

    player = for_object

    unless player.respond_to?(:x) && player.respond_to?(:y)
      raise ArgumentError, 'Given object does not have coordinate methods'
    end

    on_game_key :key_held do |event|
      case event.key
      when 'up', 'w'    then player.y -= with_speed_increment
      when 'down', 's'  then player.y += with_speed_increment
      when 'left', 'a'  then player.x -= with_speed_increment
      when 'right', 'd' then player.x += with_speed_increment
      else next
      end
    end
  end

  # Move an object to a new location.
  # You can use this to beautifully move an object to a random location without touching the dreaded rand method:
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

  # Remember to add this line to get these methods:
  # using Ruby2DieFor
  refine Object do
    # Check if self touched the given object.
    # For example:
    #   player.touched? spike
    # Returns true if the player
    def touched?(object)
      contains?(object.x, object.y)
    end

    alias_method :overlaps_with?, :touched?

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

  # Log warnings, notices, cautions, etc.
  module Logger
    COLORS = { red: 31, green: 32, yellow: 33, blue: 34 }.freeze

    # Print a message plus a little timestamp
    def log(message, with_color: nil)
      formatted_message = "[#{timestamp}] " + message
      return puts formatted_message if with_color.nil?

      warn "Invalid color: #{with_color}" unless COLORS.key?(with_color)

      puts colorize(formatted_message, with_color)
    end

    # I didn't name this 'warn' to avoid any collisions with Kernel.warn
    # Prints a message in a yellow color
    def notice(message)
      formatted = wrap_in_timestamp colorize(message, :yellow)
      puts formatted
    end

    # Prints a message in a red color
    def alert(message)
      formatted = wrap_in_timestamp colorize(message, :red)
      puts formatted
    end

    alias freak_the_fuck_out alert

    # Prints a message in a green color
    def success(message)
      formatted = wrap_in_timestamp colorize(message, :green)
      puts formatted
    end

    # Pretty print an object
    def dump(object, pretty: false)
      if pretty
        puts JSON.pretty_generate(object)
      else
        puts object.inspect
      end
    end

    # Clear the display, just like the equivalent shell command.
    def clear
      puts "\e[H\e[2J"
    end

    alias clear_screen clear

    # Write a message to the log file — logger.txt by default.
    def remember(message, in_file: 'logger.txt')
      File.open(in_file, 'a') { |f| f.puts wrap_in_timestamp(message) }
    end

    alias log_to_file remember
    alias cache remember

    private

    def timestamp
      Time.now.strftime('%I:%M:%S %p')
    end

    def wrap_in_timestamp(message)
      "[#{timestamp}] #{message}"
    end

    def colorize(message, color)
      "\e[#{COLORS[color]}m#{message}\e[0m"
    end
  end

  # A (relatively) low-level Ruby2DieFor class.
  # By low level, I mean its primary purpose is to provide structure for your (or Ruby2DieFor's classes)
  # instead of actually being used and instantiated directly.
  class Component
    def initialize
      @shapes = []
      @handlers = []
    end

    # Create a shape through this, and it gets remembered
    def draw(shape)
      @shapes << shape
      shape
    end

    # Register an event through this, and it gets remembered
    def on(event, &block)
      @handlers << Window.on(event, &block)
    end

    # Clean up everything this component brought into the world — shapes and listeners.
    # TODO: consider adding an argument to specify what to remove instead of removing everything
    def remove
      @shapes.each(&:remove)
      @handlers.each { |handler| Window.off(handler) }
      @shapes.clear
      @handlers.clear
    end
  end

  # This is used to display messages, prompts, info, guides, or any other form of text to the user.
  # It's like a normal Text object, but a bit smarter.
  #
  # Since this class is kind of weird, allow me to break down the proper usage.
  # First, you instantiate the class. Here, you provide all your style and positioning arguments — no text yet.
  # Then, you call the prompt method and pass in your prompt(s).
  # If multiple prompts are provided, it will print each in succession after the user clicks them away.
  #
  # Always remember that Prompter is write-only; it doesn't handle any input from the user.
  class Prompter
    def initialize(**style)
      @style = style
    end

    def prompt(message)
      first, *rest = Array(message)

      text = Ruby2D::Text.new(first, **@style)

      # Wait for click to hide the prompt
      click_handler = Window.on :mouse_down do |event|
        next unless text.contains?(event.x, event.y)

        text.remove
        Window.off click_handler
        prompt rest
      end
    end
  end

  # Handles focus for your event listeners.
  module Focus
    class << self
      attr_accessor :current

      def taken?
        current.nil? == false
      end

      def release(owner)
        self.current = nil if current == owner
      end
    end
  end

  # Technically attached to the Focus module,
  # but it would be ugly to nest it under it.
  # This is a smarter version of `on` insofar as it automatically handles focus for you.
  def on_game_key(type, &block)
    Window.on(type) do |event|
      block.call(event) unless Focus.taken?
    end
  end

  # A nice little textbox.
  # Basically a wrapper of Ruby2D::Text, but with a bit more spice.
  class TextBox
    attr_reader :value

    def initialize(x: 0, y: 0, width: 300, size: 24, &on_submit)
      @value = ''

      # Create the background first so the text draws on top of it
      @background = Ruby2D::Rectangle.new(
        x: x, y: y,
        width: width, height: size + 16,
        color: 'white'
      )
      @display    = Ruby2D::Text.new('', x: x + 8, y: y + 8, size: size, color: 'black')
      @shift_held = false

      Window.on :mouse_down do |event|
        if @background.touched?(event)
          Focus.current = self
        else
          Focus.release self
        end
      end

      # TODO: add a focus so when typing you don't move the player when typing keys like w, a, s, d
      Window.on :key_down do |event|
        next unless Focus.current == self

        case event.key
        when 'backspace'    then @value = @value[0...-1]
        when 'space'        then @value += ' '
        when /\A[a-z0-9]\z/
          key = if @shift_held then event.key.upcase else event.key end
          @value += key
        when 'return'       then on_submit.call(@value) if block_given?
        when 'left shift'   then @shift_held = true
        when 'right shift'  then @shift_held = false
        else next
        end

        @display.content = @value
      end

      Window.on :key_up do |event|
        next unless Focus.current == self

        case event.key
        when 'left shift'  then @shift_held = false
        when 'right shift' then on_submit.call(@value)
        else next
        end
      end
    end

    def remove
      @background.remove
      @display.remove
    end
  end

  # A little screen that displays a message along with two buttons: yes or no.
  class YesOrNo < Component
    def initialize(message:, &on_submit)
      super()

      @message = message
      draw Ruby2D::Text.new(message, x: 100, y: 0, size: 24)
      yes = draw Button.new(x: 100, y: 100, label: 'Yes', hover_color: :auto, pressed_color: :auto)
      no  = draw Button.new(x: 275, y: 100, label: 'No', hover_color: :auto, pressed_color: :auto)

      Window.on :mouse_down do |event|
        if yes.contains?(event.x, event.y)
          remove
          on_submit.call(true)
        elsif no.contains?(event.x, event.y)
          remove
          on_submit.call(false)
        end
      end
    end
  end

  # This class handles getting information from the user, such as strings or booleans.
  #   Interrogator.new to_collect: :string  # user gets open ended questions
  #   Interrogator.new to_collect: :boolean # user gets yes or no questions
  # You'll also want to attach a callback to handle the input:
  #   Interrogator.new to_collect: :string do |input|
  #     process input
  #   end
  class Interrogator < Component
    def initialize(to_collect:, **style)
      super()

      @type  = to_collect.to_sym
      @style = style
    end

    def prompt(message, &on_submit)
      if @type == :string
        draw Ruby2D::Text.new(message, **@style)
        textbox = TextBox.new(x: 100, y: 100, size: 24) do |input|
          on_submit.call(input)
          remove
        end
        draw textbox
      elsif @type == :boolean
        yesorno = YesOrNo.new(message: message) do |input|
          on_submit.call(input)
          remove
        end
        draw yesorno
      end
    end
  end

  # A custom class for keeping score.
  # Note that inasmuch as this is a Counter, you should only use it to track integers.
  # Example:
  #   Counter.new to_track: :score
  # You'll get a new piece of text reading:
  #   Score: 0
  #
  # You can also clamp the counter to a min/max value — for example, here's a tracker that stays between 96 and 100:
  #   Counter.new to_track: :score, clamp_min: 96, clamp_max: 100
  # Now if you call drop when the value is 96, it won't go any lower,
  # and if you bump when the value is 100, it won't go any higher.
  # Also, if you call reset, the value will be set to the clamp_min
  # Also note that this counter will start at the minimum value — 96 in this case.
  #
  # There's no need to set clamp_min to zero — the Counter class will already stop at zero unless overridden.
  class Counter < Ruby2D::Text
    def initialize(to_track:, clamp_min: nil, clamp_max: nil)
      @tracking = to_track.capitalize
      @value    = clamp_min || 0
      @clamp = { min: clamp_min, max: clamp_max }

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
      @value += increment unless @clamp[:max] && @value.greater_than_or_equal_to?(@clamp[:max])
      self.content = "#{@tracking}: #{@value}"
    end

    # Drop the value all the way back to zero; reset the counter.
    def reset
      @value = @clamp[:min] || 0
      self.content = "#{@tracking}: #{@value}"
    end

    # Drop the value by one, or another increment, like with bump.
    def drop(increment = 1, go_into_negatives: false)
      return if @value.zero? && !go_into_negatives

      @value -= increment unless @clamp[:min] && @value.less_than_or_equal_to?(@clamp[:min])
      self.content = "#{@tracking}: #{@value}"
    end

    # Change the value to a new value —
    # best for huge changes as opposed to using drop or bump a million times.
    #
    # Note that this will ignore any clamps by default.
    # If you don't want that, then pass clamp: true
    def change_value_to(new_value, clamp: false)
      if clamp
        return if @clamp[:min] && new_value < @clamp[:min]
        return if @clamp[:max] && new_value > @clamp[:max]
      else
        @value = new_value
      end

      self.content = "#{@tracking}: #{@value}"
    end
  end

  # Just like the Counter class, but for non-integer values — mainly strings, although booleans can also be used.
  # Instead of tracking a number — like a goal count or something — you pin a value, such as
  # (Work in Progress; TODO)
  class Pin; end

  # A couple of test shapes — circles, squares, etc. — to test features quickly and easily.
  module TestShapes
    # TODO: add random stuff — random x, y, radius, etc.
    def test_circle
      Circle.new(x: 200, y: 200, radius: 50, color: 'random')
    end

    def test_square
      Square.new(x: 100, y: 100, size: 50, color: 'random')
    end

    def test_triangle
      Triangle.new(x: 100, y: 100, size: 50, color: 'random')
    end

    RANDOM_OBJECTS = %i[test_circle test_square test_triangle].freeze
    def random_test_object
      method = RANDOM_OBJECTS.sample
      send(method)
    end

    # A little player square — comes with a player controller too!
    def player
      player = Square.new(x: 100, y: 100, size: 50, color: 'red')
      implement :player_controller, for_object: player
      player
    end
  end

  # Store little tidbits of information
  # Cacher uses YAML and writes to a file, so you really shouldn't be using this for any performance critical things;
  # only use it for things like user configuration and flags.
  module Cacher
    extend self

    CACHE_LOCATION = 'cache.yaml'

    def cache(key, value)
      data = cached_data
      data[key] = value
      save data
      value
    end

    def fetch(key)
      cached_data[key]
    end

    alias retrieve fetch

    def key_in_cache?(key)
      cached_data.key?(key)
    end

    alias cache_has? key_in_cache?
    alias cache_contains? key_in_cache?

    def wipe_cache
      save :nothing
    end

    alias wipe wipe_cache
    alias clear wipe_cache

    # TODO: maybe add a remove_key! (note the bang) variant
    def remove_key(key)
      data = cached_data
      return false unless data.key?(key)

      data.delete key
      save data
      true
    end

    # Turn the value associated with the given key into nil
    def reset_key(key)
      return false unless key_in_cache? key

      cache(key, nil)
      true
    end

    private

    def cached_data
      return {} unless File.exist?(CACHE_LOCATION)

      YAML.load_file(CACHE_LOCATION, permitted_classes: [Symbol]) || {}
    end

    # Write data to the cache file
    # You can also pass in :nothing — save :nothing — which is equivalent to save {}
    def save(data)
      data = {} if data == :nothing
      File.open(CACHE_LOCATION, 'w') { |f| f.write data.to_yaml }
    end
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
end

# Temporary test stuff
if __FILE__ == $PROGRAM_NAME
  # The user should probably get all of this autoloaded
  extend Ruby2DieFor
  extend Ruby2DieFor::Logger
  extend Ruby2DieFor::TestShapes
  using Ruby2DieFor

  player = Square.new(x: 100, y: 100, size: 50, color: 'red')

  implement :player_controller, for_object: player

  # enemy = Circle.new(x: 200, y: 200, radius: 50, color: 'blue')

  relocate player, x: 20, y: 20

  on :key_down do |event|
    if event.key?('t')
      log "Window height: #{Window.height}"
      log "Window width: #{Window.width}"

      log "Player x: #{player.x}"
      log "Player y: #{player.y}"
    end

    # clear if event.key?('c')
  end

  when_user_presses :c do
    clear
  end

  # Ruby2DieFor::YesOrNo.new(message: 'yes or no?') do |input|
  #   notice "You said: #{input}"
  # end

  # score_counter = Ruby2DieFor::Counter.new to_track: :score, clamp_min: 5, clamp_max: 10
  # when_user_presses :u do
  #   score_counter.bump
  # end
  #
  # when_user_presses :l do
  #   score_counter.drop
  # end

  # prompt = Ruby2DieFor::Prompter.new
  # prompt.prompt(['Hello', 'This is another message', 'and this is my final message.', 'Just kidding!'])

  # Button.new(label: 'Hi', x: 100, y: 100, color: 'red', hover_color: :auto, pressed_color: :auto) do
  #   notice 'clicked'
  # end

  # Ruby2DieFor::TextBox.new(x: 100, y: 100, size: 24) do |value|
  #   notice "You submitted: #{value}"
  # end

  show
end
