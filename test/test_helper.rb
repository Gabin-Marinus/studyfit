ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"
require_relative "support/fake_llm"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Never call the real Gemini API from tests.
    setup do
      FakeLLM.reset!
      Coach.client_factory = -> { FakeLLM.new }
    end

    teardown do
      Coach.client_factory = nil
    end

    def sample_plan_data
      plans(:planned_v1).data
    end
  end
end
