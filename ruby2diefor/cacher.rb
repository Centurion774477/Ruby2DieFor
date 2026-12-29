# frozen_string_literal: true

module Ruby2DieFor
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
end
