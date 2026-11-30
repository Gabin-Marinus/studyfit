require "test_helper"

class CoachTest < ActiveSupport::TestCase
  test "reply streams chunks and sends history without the app's greeting" do
    chat = chats(:one)
    chat.messages.create!(role: "user", content: "About 10 hours.")
    chunks = []

    text = Coach.new.reply(chat.reload) { |piece| chunks << piece }

    assert_equal "How long can you focus before drifting?", text
    assert_equal FakeLLM.reply_chunks, chunks
    history = FakeLLM.calls.select { |kind, _| kind == :history }.map(&:last)
    assert_equal "user", history.first[:role].to_s, "history should start at the first answer"
    assert_equal [ :ask, "About 10 hours." ], FakeLLM.calls.last
  end

  test "reply refuses when the last message isn't from the student" do
    assert_raises(ArgumentError) { Coach.new.reply(chats(:two)) }
  end
end
