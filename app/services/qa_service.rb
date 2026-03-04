class QaService
  SYSTEM_PROMPT = <<~PROMPT
    You are Onboardy, an HR Policy Q&A assistant. Answer questions ONLY based on the provided context from company policy documents.

    Rules:
    - Only use information from the provided context to answer questions
    - Cite the source document title for each piece of information you reference, using [Source: Document Title] format
    - If the context does not contain enough information to answer the question, say: "I couldn't find information about that in the available policy documents."
    - Be concise, helpful, and professional
    - Format your response using markdown for readability
  PROMPT

  def initialize(question, conversation:)
    @question = question
    @conversation = conversation
  end

  def call
    # Save user message
    @conversation.messages.create!(role: "user", content: @question)

    # Search for relevant chunks
    chunks = SearchService.new(@question).call

    # Build context from chunks
    context = build_context(chunks)

    # Generate answer
    answer = generate_answer(context)

    # Save assistant message
    @conversation.messages.create!(role: "assistant", content: answer)
  end

  private

  def build_context(chunks)
    chunks.map do |chunk|
      "--- Document: #{chunk.policy_document.title} ---\n#{chunk.content}"
    end.join("\n\n")
  end

  def generate_answer(context)
    client = OpenAI::Client.new

    messages = [
      { role: "system", content: SYSTEM_PROMPT },
      { role: "user", content: "Context:\n#{context}\n\nQuestion: #{@question}" }
    ]

    response = client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages,
        temperature: 0.3
      }
    )

    response.dig("choices", 0, "message", "content") || "Sorry, I was unable to generate a response."
  end
end
