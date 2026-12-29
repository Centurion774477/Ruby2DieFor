# frozen_string_literal: true

module Ruby2DieFor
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
end