# frozen_string_literal: true

require "test_helper"

class PreloaderHasOneTest < ActiveSupport::TestCase
  def test_has_one_preloader_returns_correct_results
    user = User.create(id: 1)
    Account.create(id: 1)
    account = user.create_account

    assert_equal(account, User.includes(:account).find(1).account)
  end
end
