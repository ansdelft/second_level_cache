# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::Associations::Preloader::Association
  def loader_query
    ::ActiveRecord::Associations::Preloader::Association::LoaderQuery.new(self, scope, association_key_name)
  end

  module LoaderQuery
    attr_reader(:association)

    delegate(:klass, to: :association)

    def initialize(association, scope, association_key_name)
      @association = association
      @scope = scope
      @association_key_name = association_key_name
    end

    def reflection
      association.send(:reflection)
    end

    def load_records_for_keys(keys, &)
      return super unless klass.second_level_cache_enabled?
      return super unless reflection.is_a?(::ActiveRecord::Reflection::BelongsToReflection)
      return super if klass.default_scopes.present? || reflection.scope
      return super if association_key_name.to_s != klass.primary_key

      ids = keys.to_a
      cache_keys = ids.map { klass.second_level_cache_key(it) }
      cached = SecondLevelCache.cache_store.read_multi(*cache_keys).values
      cached_records = SecondLevelCache::RecordMarshal.load_multi(cached, &)
      hit_ids = cached_records.map { it.read_attribute(association_key_name).to_s }
      missed_ids = ids.map(&:to_s) - hit_ids
      ActiveSupport::Notifications.instrument(
        "preload.second_level_cache", key: association_key_name, hit: hit_ids, miss: missed_ids
      )
      return SecondLevelCache::RecordRelation.new(cached_records) if missed_ids.empty?

      records_from_db = super(missed_ids.to_set, &)
      write_second_level_cache_multi(records_from_db)

      SecondLevelCache::RecordRelation.new(records_from_db + cached_records)
    end

    private def write_second_level_cache_multi(records)
      return if records.empty?

      entries = records.to_h { [it.second_level_cache_key, SecondLevelCache::RecordMarshal.dump(it)] }
      expires_in = klass.base_class.second_level_cache_options[:expires_in]
      SecondLevelCache.cache_store.write_multi(entries, expires_in:)
    end
  end
end
