# frozen_string_literal: true

module SecondLevelCache::Mixin
  extend ActiveSupport::Concern

  module ClassMethods
    attr_reader(:second_level_cache_options)

    delegate(:cache_store, :cache_key_prefix, to: SecondLevelCache)

    def second_level_cache(options = {})
      @second_level_cache_enabled = true
      @second_level_cache_options = options
      @second_level_cache_options[:version] ||= 0
      @second_level_cache_options[:expires_in] ||= 1.week
      relation.class.prepend(SecondLevelCache::ActiveRecord::FinderMethods)
      prepend(SecondLevelCache::ActiveRecord::Core)
    end

    def second_level_cache_enabled?
      return false unless defined?(@second_level_cache_enabled)

      @second_level_cache_enabled == true && SecondLevelCache.cache_enabled?
    end

    def without_second_level_cache(&)
      SecondLevelCache.without_second_level_cache(&) if block_given?
    end

    def cache_version
      @cache_version ||= begin
        attr_list = attribute_types.map { |name, type| "#{name}: #{type.type}" }.join(", ")
        "#{second_level_cache_options[:version]}/#{Digest::MD5.hexdigest(attr_list)}"
      end
    end

    def second_level_cache_key(id)
      "#{cache_key_prefix}/#{table_name.downcase}/#{id}/#{cache_version}"
    end

    def read_second_level_cache(id)
      return unless second_level_cache_enabled?

      SecondLevelCache::RecordMarshal.load(SecondLevelCache.cache_store.read(second_level_cache_key(id)))
    end

    def expire_second_level_cache(id)
      return unless second_level_cache_enabled?

      SecondLevelCache.cache_store.delete(second_level_cache_key(id))
    end
  end

  def second_level_cache_key
    base_klass.second_level_cache_key(id)
  end

  def base_klass
    self.class.base_class
  end

  def expire_second_level_cache
    return unless base_klass.second_level_cache_enabled?

    SecondLevelCache.cache_store.delete(second_level_cache_key)
  end

  def write_second_level_cache
    return unless base_klass.second_level_cache_enabled?

    expires_in = base_klass.second_level_cache_options[:expires_in]
    SecondLevelCache.cache_store.write(second_level_cache_key, SecondLevelCache::RecordMarshal.dump(self), expires_in:)
  end

  alias_method(:update_second_level_cache, :write_second_level_cache)
end
