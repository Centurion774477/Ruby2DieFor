# frozen_string_literal: true

module Ruby2DieFor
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
end