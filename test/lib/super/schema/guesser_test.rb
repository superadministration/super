# typed: false

require "test_helper"

module Super
  class SchemaGuesserTest < ActiveSupport::TestCase
    include CustomDatabaseSchema

    custom_schema do
      ActiveRecord::Schema.define(version: 1) do
        create_table :accounts do |t|
          t.string :password
          t.string :password_digest
          t.string :encrypted_pin
          t.string :reset_token
          t.string :token
          t.string :client_secret
          t.string :name
          t.string :email
          t.string :tax_number
          t.integer :tokens_used
          t.string :city
          t.string :country
        end
      end
    end

    class Account < ActiveRecord::Base
      self.table_name = "accounts"
    end

    def test_credentials_are_never_guessed
      filter_parameters_are([])

      expected = %w[id name email tax_number tokens_used city country]
      assert_equal(expected, guessed_display(:show))
      assert_equal(expected, guessed_filter)
      assert_equal(expected - ["id"], guessed_form)
    end

    def test_filter_parameters_are_never_guessed
      block_matching_city = ->(key, value) { value.replace("hidden") if key == "city" }
      filter_parameters_are([:tax, /\Aemail\z/, block_matching_city])

      expected = %w[id name tokens_used country]
      assert_equal(expected, guessed_display(:show))
      assert_equal(expected, guessed_filter)
      assert_equal(expected - ["id"], guessed_form)
    end

    def test_index_limit_ignores_credentials
      filter_parameters_are([])

      assert_equal(%w[id name email tax_number tokens_used], guessed_display(:index))
    end

    private

    def filter_parameters_are(filter_parameters)
      Rails.application.config.stubs(:filter_parameters).returns(filter_parameters)
    end

    def guessed_display(action)
      Display.new { |fields, type|
        Display::Guesser.new(
          model: Account,
          action: ActionInquirer.new(ActionInquirer.default_for_resources, action),
          fields: fields,
          type: type
        ).call
      }.each_attribute_name.to_a
    end

    def guessed_form
      Form.new { |fields, type|
        Form::Guesser.new(model: Account, fields: fields, type: type).call
      }.each_attribute_name.to_a
    end

    def guessed_filter
      Filter.new { |fields, type|
        Filter::Guesser.new(model: Account, fields: fields, type: type).call
      }.fields.keys
    end
  end
end
