# Stands in for RubyLLM in tests: records what was sent and returns canned output.
class FakeLLM
  Response = Struct.new(:content, :parsed)
  Chunk = Struct.new(:content)

  class << self
    attr_accessor :reply_chunks, :parsed, :error, :calls

    def reset!
      self.reply_chunks = [ "How long can you ", "focus before drifting?" ]
      self.parsed = nil
      self.error = nil
      self.calls = []
    end
  end

  def with_instructions(text, **) = tap { record(:instructions, text) }
  def with_schema(schema) = tap { record(:schema, schema) }
  def add_message(role:, content:) = tap { record(:history, { role:, content: }) }

  def ask(text)
    record(:ask, text)
    raise self.class.error if self.class.error
    self.class.reply_chunks.each { |c| yield Chunk.new(c) } if block_given?
    Response.new(self.class.reply_chunks.join, self.class.parsed)
  end

  private
    def record(kind, value) = self.class.calls << [ kind, value ]
end
