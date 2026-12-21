# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::Associations::BelongsToAssociation
  def find_target(...)
    return super unless klass.second_level_cache_enabled?
    return super if klass.default_scopes.present? || reflection.scope
    return super if reflection.active_record_primary_key.to_s != klass.primary_key

    record = klass.read_second_level_cache(second_level_cache_key)
    return record.tap { set_inverse_instance(it) } if record

    super&.tap do |found|
      set_inverse_instance(found)
      found.write_second_level_cache
    end
  end

  private def second_level_cache_key
    owner[reflection.foreign_key]
  end
end
