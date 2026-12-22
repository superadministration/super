# typed: false

require "test_helper"

class ForgeryProtectionTest < ActionDispatch::IntegrationTest
  setup do
    @original_allow_forgery_protection = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
  end

  teardown do
    ActionController::Base.allow_forgery_protection = @original_allow_forgery_protection
  end

  def test_rejects_writes_without_a_token
    assert_no_difference(-> { Ship.count }) do
      assert_raises(ActionController::InvalidAuthenticityToken) do
        post admin_ships_path, params: {ship: {name: "USS Defiant"}}
      end
    end
  end

  def test_accepts_writes_with_a_token
    get new_admin_ship_path
    token = css_select("form input[name='authenticity_token']").first["value"]

    assert_difference(-> { Ship.count }) do
      post admin_ships_path, params: {ship: {name: "USS Defiant"}, authenticity_token: token}
    end
  end
end
