# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::Persistence
  def update_columns(attributes)
    super.tap { update_second_level_cache }
  end

  def reload(options = nil)
    expire_second_level_cache
    super
  end

  def touch(*names, **opts)
    super.tap { update_second_level_cache }
  end
end
