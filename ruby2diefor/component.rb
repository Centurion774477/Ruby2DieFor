# frozen_string_literal: true

module Ruby2DieFor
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
end
