# frozen_string_literal: true

module Ruby2DieFor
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
end
