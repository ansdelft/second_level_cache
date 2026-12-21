# frozen_string_literal: true

require "active_support"
require "active_support/core_ext"
require "active_record"
require "zeitwerk"

loader = Zeitwerk::Loader.for_gem
loader.setup

module SecondLevelCache
  class << self
    delegate(:cache_store, :cache_key_prefix, to: Config)

    def configure
      block_given? ? yield(Config) : Config
    end

    def without_second_level_cache
      old_cache_enabled = ActiveSupport::IsolatedExecutionState[:slc_cache_enabled]
      self.cache_enabled = false

      yield
    ensure
      self.cache_enabled = old_cache_enabled
    end

    def cache_enabled?
      return false if cache_store.is_a?(ActiveSupport::Cache::NullStore)

      ActiveSupport::IsolatedExecutionState[:slc_cache_enabled] != false
    end

    def cache_enabled=(cache_enabled)
      ActiveSupport::IsolatedExecutionState[:slc_cache_enabled] = cache_enabled
    end
  end
end

SecondLevelCache::LogSubscriber.attach_to(:second_level_cache)

ActiveSupport.on_load(:active_record, run_once: true) do
  include(SecondLevelCache::Mixin)
  prepend(SecondLevelCache::ActiveRecord::Base)
  extend(SecondLevelCache::ActiveRecord::FetchByUniqKey)
  prepend(SecondLevelCache::ActiveRecord::Persistence)

  ActiveRecord::Associations::BelongsToAssociation.prepend(SecondLevelCache::ActiveRecord::Associations::BelongsToAssociation)
  ActiveRecord::Associations::HasOneAssociation.prepend(SecondLevelCache::ActiveRecord::Associations::HasOneAssociation)
  ActiveRecord::Relation.prepend(SecondLevelCache::ActiveRecord::FinderMethods)
  ActiveRecord::Associations::Preloader::Association.prepend(SecondLevelCache::ActiveRecord::Associations::Preloader::Association)
  ActiveRecord::Associations::Preloader::Association::LoaderQuery.prepend(
    SecondLevelCache::ActiveRecord::Associations::Preloader::Association::LoaderQuery
  )
end
