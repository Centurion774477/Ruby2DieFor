# frozen_string_literal: true

module Ruby2DieFor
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
end
