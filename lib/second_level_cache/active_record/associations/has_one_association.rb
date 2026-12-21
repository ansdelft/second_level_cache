# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::Associations::HasOneAssociation
  def find_target(...)
    return super unless klass.second_level_cache_enabled?
    return super if klass.default_scopes.present? || reflection.scope

    through = reflection.options[:through]
    if through
      return super unless owner.class.reflections[through.to_s].klass.second_level_cache_enabled?

      record = find_through(through)
    else
      uniq_keys = {reflection.foreign_key => owner[reflection.active_record_primary_key]}
      uniq_keys[reflection.type] = owner.class.base_class.name if reflection.options[:as]
      record = klass.fetch_by_uniq_keys(uniq_keys)
    end

    record&.tap { set_inverse_instance(it) }
  end

  private def find_through(through)
    through_record = owner.public_send(through)
    return unless through_record

    reflection.klass.find(through_record.read_attribute(reflection.foreign_key))
  rescue ::ActiveRecord::RecordNotFound
    nil
  end
end
