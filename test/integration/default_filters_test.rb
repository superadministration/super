# typed: false

require "test_helper"

module DefaultFiltersAssertions
  private

  def offered_filters
    css_select("[name^='f[']").map { |field| field["name"][/\Af\[(\w+)\]/, 1] }.uniq
  end
end

class DefaultFiltersForHiddenColumnTest < ActionDispatch::IntegrationTest
  include DefaultFiltersAssertions

  controller(Admin::ShipsController) do
    def display_schema
      Super::Display.new do |fields, type|
        fields[:name] = type.string
        fields[:registry] = type.string if current_action.show?
        fields[:id] = type.computed { |id| "Ship ##{id}" }
      end
    end
  end

  def test_only_visible_columns_are_offered
    get anonymous_path

    assert_equal(%w[name registry], offered_filters)
  end

  def test_filtering_by_hidden_column_has_no_effect
    get anonymous_path(f: {class_name: {contain: {q: "no ship has this class"}}})

    assert_select("tbody tr", Ship.count)
  end

  def test_filtering_by_visible_column
    get anonymous_path(f: {name: {contain: {q: "Enterprise"}}})

    assert_select("tbody tr", Ship.where("name LIKE ?", "%Enterprise%").count)
  end
end

class DefaultFiltersForDefaultDisplayTest < ActionDispatch::IntegrationTest
  include DefaultFiltersAssertions

  def test_columns_beyond_the_index_limit_are_offered
    get admin_sinks_path

    assert_equal(Sink.attribute_names.sort, offered_filters.sort)
  end
end

class DefaultFiltersForAssociationTest < ActionDispatch::IntegrationTest
  include DefaultFiltersAssertions

  def test_foreign_key_of_visible_association_is_offered
    get admin_member_favorite_things_path(members(:picard))

    assert_equal(%w[member_id name], offered_filters.sort)
  end
end
