# frozen_string_literal: true

module Ruby2DieFor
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
end
