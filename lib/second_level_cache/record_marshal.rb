# frozen_string_literal: true

module SecondLevelCache::RecordMarshal
  class << self
    def dump(record)
      [record.class.name, record.attributes_before_type_cast]
    end

    def load(serialized, &)
      return unless serialized

      serialized[0].constantize.instantiate(serialized[1], &)
    end

    def load_multi(serializeds, &)
      serializeds.map { load(it, &) }
    end
  end
end
