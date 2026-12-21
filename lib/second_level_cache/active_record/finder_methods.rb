# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::FinderMethods
  def find_one(id)
    return super unless cachable?

    record = klass.read_second_level_cache(id)
    return record if record && where_values_match_cache?(record)

    super.tap(&:write_second_level_cache)
  end

  def first(limit = nil)
    return super if limit.to_i > 1
    return super unless cachable?

    if where_values_hash.length == 1 && where_values_hash.key?(primary_key)
      record = klass.read_second_level_cache(where_values_hash[primary_key])
      return record if record
    end

    super.tap { it&.write_second_level_cache }
  end

  private def cachable?
    second_level_cache_enabled? &&
      limit_one? &&
      includes_values.blank? &&
      preload_values.blank? &&
      eager_load_values.blank? &&
      select_values.blank? &&
      order_values_can_cache? &&
      readonly_value.blank? &&
      joins_values.blank? &&
      !klass.locking_enabled? &&
      where_clause_predicates_all_equality?
  end

  private def order_values_can_cache?
    return true if order_values.empty?
    return false unless order_values.one?
    return true if order_values.first == klass.primary_key
    return false unless order_values.first.is_a?(::Arel::Nodes::Ordering)
    return true if order_values.first.expr == klass.primary_key

    order_values.first.expr.try(:name) == klass.primary_key
  end

  private def where_clause_predicates_all_equality?
    where_clause.send(:predicates).size == where_values_hash.size
  end

  private def where_values_match_cache?(record)
    where_values_hash.all? do |key, value|
      if value.is_a?(Array)
        value.include?(record.read_attribute(key))
      else
        record.read_attribute(key) == value
      end
    end
  end

  private def limit_one?
    limit_value.blank? || limit_value == 1
  end
end
