# frozen_string_literal: true

require "bundler/setup"
require "minitest/autorun"
require "active_support/all"
require "active_record"
require "active_record/testing/query_assertions"

ActiveSupport.test_order = :random
ActiveSupport.run_load_hooks(:active_record, ActiveRecord::Base)

require "second_level_cache"

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")

require "model/application_record"
require "model/user"
require "model/book"
require "model/image"
require "model/topic"
require "model/post"
require "model/order"
require "model/order_item"
require "model/account"
require "model/animal"
require "model/contribution"

SecondLevelCache.configure do |config|
  config.cache_store = ActiveSupport::Cache::MemoryStore.new
end

class ActiveSupport::TestCase
  include ActiveRecord::Assertions::QueryAssertions

  setup do
    SecondLevelCache.cache_store.clear
  end

  def assert_cache_calls(expected, &)
    calls = Hash.new(0)
    callback = ->(name, *) { calls[name.delete_prefix("cache_").delete_suffix(".active_support").to_sym] += 1 }
    ActiveSupport::Notifications.subscribed(callback, /\Acache_.*\.active_support\z/, &)
    assert_equal(expected, calls)
  end

  teardown do
    connection = ActiveRecord::Base.lease_connection
    connection.tables.each { connection.delete("DELETE FROM #{connection.quote_table_name(it)}") }
  end
end
