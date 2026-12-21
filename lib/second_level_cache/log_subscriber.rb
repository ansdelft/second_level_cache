# frozen_string_literal: true

class SecondLevelCache::LogSubscriber < ActiveSupport::LogSubscriber
  def preload(event)
    prefix = color("SecondLevelCache", CYAN)
    miss_ids = Array(event.payload[:miss]).join(",")
    hit_ids = Array(event.payload[:hit]).join(",")
    debug("  #{prefix} preload #{event.payload[:key]} miss [#{miss_ids}], hit [#{hit_ids}]")
  end
end
