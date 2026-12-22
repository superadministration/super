# typed: false

require "test_helper"

class CsvTest < ActionDispatch::IntegrationTest
  test "get index csv gets a csv" do
    get admin_members_path(format: "csv")
    CSV.parse(response.body)
  end

  test "csv links keep the current query" do
    get admin_members_path(page: 2, f: {name: {contain: {q: "Picard"}}})

    assert_equal(
      [
        admin_members_path(format: "csv", page: 2, f: {name: {contain: {q: "Picard"}}}),
        admin_members_path(format: "csv", page: 2, f: {name: {contain: {q: "Picard"}}}, _all_pages: 1)
      ].map { |link| parse_link(link) },
      csv_links.map { |link| parse_link(link) }
    )
  end

  test "csv links keep the parent resource" do
    get admin_member_favorite_things_path(members(:picard))

    expected_path = admin_member_favorite_things_path(members(:picard), format: "csv")
    assert_equal([expected_path, expected_path], csv_links.map { |link| parse_link(link).first })
  end

  test "csv links can't be turned into scripts" do
    get admin_members_path, params: {script_name: "javascript:alert(1)//"}
    assert_csv_links_stay_on_members_index

    get admin_members_path, params: {protocol: "javascript", host: "%0aalert(1)//"}
    assert_csv_links_stay_on_members_index
  end

  test "csv links can't point to another site" do
    get admin_members_path, params: {host: "evil.test", port: "8080"}
    assert_csv_links_stay_on_members_index
  end

  private

  def csv_links
    css_select("details-dialog a").map { |link| link["href"] }
  end

  def parse_link(link)
    path, query = link.split("?", 2)
    [path, Rack::Utils.parse_nested_query(query)]
  end

  def assert_csv_links_stay_on_members_index
    expected_path = admin_members_path(format: "csv")
    assert_equal([expected_path, expected_path], csv_links.map { |link| parse_link(link).first })
  end
end

class CsvDisabledTest < ActionDispatch::IntegrationTest
  controller(Admin::MembersController) do
    def csv_enabled?
      false
    end
  end

  test "get index csv redirects back to the index html" do
    get anonymous_path(format: "csv", something: "random")
    assert_redirected_to(anonymous_path(something: "random"))
  end
end
