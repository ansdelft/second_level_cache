# frozen_string_literal: true

require "test_helper"

class EagerLoadTest < ActiveSupport::TestCase
  def test_every_file_defines_its_constant
    assert_nothing_raised { Zeitwerk::Loader.eager_load_all }
  end
end
