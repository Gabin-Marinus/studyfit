# Everything StudyFit asks Gemini goes through here, so tests can swap in a
# fake client and never spend API quota.
class Coach
  INTERVIEW_PROMPT = Rails.root.join("app/prompts/interview.md")
  # free-tier models tried in order when the default one is overloaded
  FALLBACK_MODELS = %w[gemini-3.5-flash-lite gemini-3.7-flash].freeze

  SESSION = {
    type: "object",
    properties: {
      time:    { type: "string", description: "Start time, e.g. 09:00" },
      minutes: { type: "integer" },
      focus:   { type: "string", description: "Subject or topic, short" },
      method:  { type: "string", description: "Technique, e.g. Active recall" }
    },
    required: %w[time minutes focus method]
  }.freeze

  PLAN_SCHEMA = {
    type: "object",
    properties: {
      subject:  { type: "string", description: "What they are studying for, short" },
      overview: { type: "string", description: "One or two plain sentences" },
      session_length: {
        type: "object",
        properties: { value: { type: "string" }, why: { type: "string" } },
        required: %w[value why]
      },
      best_times: {
        type: "object",
        properties: { value: { type: "string" }, why: { type: "string" } },
        required: %w[value why]
      },
      techniques: {
        type: "array",
        items: {
          type: "object",
          properties: { name: { type: "string" }, how: { type: "string" }, why: { type: "string" } },
          required: %w[name how why]
        }
      },
      stop_doing: {
        type: "array",
        items: {
          type: "object",
          properties: { habit: { type: "string" }, why: { type: "string" } },
          required: %w[habit why]
        }
      },
      week: {
        type: "array",
        items: {
          type: "object",
          properties: {
            day: { type: "string", enum: Plan::DAYS },
            sessions: { type: "array", items: SESSION }
          },
          required: %w[day sessions]
        }
      }
    },
    required: %w[subject overview session_length best_times techniques stop_doing week]
  }.freeze

  ADAPT_SCHEMA = {
    type: "object",
    properties: {
      changes_summary: { type: "string", description: "2 to 4 plain sentences, addressed to the student, naming what changed and which check-in caused it" },
      plan: PLAN_SCHEMA
    },
    required: %w[changes_summary plan]
  }.freeze

  class << self
    # Replaced in tests with a fake that responds to the same calls.
    attr_writer :client_factory

    def client
      (@client_factory || -> { RubyLLM.chat.with_fallbacks(*FALLBACK_MODELS) }).call
    end
  end

  # Streams the coach's next reply. Yields each text chunk; returns the full text.
  def reply(chat)
    llm = self.class.client.with_instructions(File.read(INTERVIEW_PROMPT))
    history = chat.history_for_model
    question = history.last
    raise ArgumentError, "last message must be from the student" unless question&.user?

    # the app shows the greeting itself, so the model's history starts at the first answer
    history[0...-1].drop_while(&:assistant?).each do |m|
      llm.add_message(role: m.role.to_sym, content: m.content)
    end

    text = +""
    llm.ask(question.content) do |chunk|
      piece = chunk.content.to_s
      next if piece.empty?
      text << piece
      yield piece if block_given?
    end
    text
  end

  def extract_plan(chat)
    llm = self.class.client.with_schema(PLAN_SCHEMA)
    response = llm.ask(<<~PROMPT)
      Below is a study-coach interview. Turn the plan the coach gave into structured data.
      Use only what the coach actually recommended and what the student said. Every "why"
      is one short sentence naming the student's answer it is based on. Include all seven
      days in "week"; a rest day has an empty sessions list.

      #{chat.transcript}
    PROMPT
    response.parsed
  end

  def adapt_plan(plan, check_ins)
    llm = self.class.client.with_schema(ADAPT_SCHEMA)
    notes = check_ins.map do |c|
      "- #{c.created_at.to_date}: #{c.feeling_label}#{", #{c.minutes} min" if c.minutes}#{". #{c.note}" if c.note.present?}"
    end.join("\n")

    response = llm.ask(<<~PROMPT)
      You are StudyFit, a study coach. Adjust next week's plan based on how the student's
      sessions went. Keep what works; change what didn't. Use research-backed methods only
      (active recall, spaced repetition, practice tests, short breaks), never learning styles.
      Keep every "why" tied to something the student said or a check-in.

      Current plan (JSON):
      #{plan.data.to_json}

      Check-ins since this plan was made:
      #{notes}

      Original interview:
      #{plan.chat.transcript}
    PROMPT
    response.parsed
  end
end
