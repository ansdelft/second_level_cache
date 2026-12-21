# frozen_string_literal: true

module SecondLevelCache::ActiveRecord::Core
  def self.prepended(base)
    class << base
      prepend(ClassMethods)
    end
  end

  module ClassMethods
    def find(*ids)
      return all.find(ids.first) if ids.size == 1

      super
    end
  end
end
