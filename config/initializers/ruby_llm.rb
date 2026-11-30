RubyLLM.configure do |config|
  config.gemini_api_key = ENV["GEMINI_API_KEY"]
  config.default_model = "gemini-3.8-flash"

  # Fail fast instead of hanging when Gemini is slow or overloaded.
  config.connect_timeout = 10
  config.request_timeout = 45
  config.stream_idle_timeout = 20
  config.max_retries = 1
  config.retry_interval = 1
end
