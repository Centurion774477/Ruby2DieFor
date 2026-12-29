# frozen_string_literal: true

module Ruby2DieFor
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
end
