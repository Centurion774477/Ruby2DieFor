# frozen_string_literal: true

module Ruby2DieFor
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
        if @background.contains?(event.x, event.y)
          Focus.current = self
        else
          Focus.release self
        end
      end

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
end
