# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::FetchByUniqKey
  def fetch_by_uniq_keys(where_values)
    cache_key = cache_uniq_key(where_values)
    obj_id = SecondLevelCache.cache_store.read(cache_key)
    record = find_cached(obj_id) if obj_id
    return record if record_attributes_equal_where_values?(record, where_values)

    record = where(where_values).first
    if record
      SecondLevelCache.cache_store.write(cache_key, record.id)
    else
      SecondLevelCache.cache_store.delete(cache_key)
    end
    record
  end

  def fetch_by_uniq_keys!(where_values)
    fetch_by_uniq_keys(where_values) || raise(::ActiveRecord::RecordNotFound)
  end

  def fetch_by_uniq_key(value, uniq_key_name)
    fetch_by_uniq_keys(uniq_key_name => value)
  end

  def fetch_by_uniq_key!(value, uniq_key_name)
    fetch_by_uniq_key(value, uniq_key_name) || raise(::ActiveRecord::RecordNotFound)
  end

  private def find_cached(id)
    find(id)
  rescue ::ActiveRecord::RecordNotFound
    nil
  end

  private def cache_uniq_key(where_values)
    keys = where_values.map do |key, value|
      value = Digest::MD5.hexdigest(value) if value.respond_to?(:size) && value.size >= 32
      [key, value].join("_")
    end

    "#{SecondLevelCache.cache_key_prefix}/uniq_key_#{name}_#{keys.join(",")}"
  end

  private def record_attributes_equal_where_values?(record, where_values)
    where_values.all? { |key, value| record&.read_attribute(key) == type_for_attribute(key).cast(value) }
  end
end
