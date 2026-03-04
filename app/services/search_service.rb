class SearchService
  def initialize(query, limit: 5)
    @query = query
    @limit = limit
  end

  def call
    query_embedding = embed(@query)

    PolicyChunk.search(query_embedding, limit: @limit).includes(:policy_document)
  end

  private

  def embed(text)
    client = OpenAI::Client.new

    response = client.embeddings(
      parameters: {
        model: "text-embedding-3-small",
        input: text
      }
    )

    response.dig("data", 0, "embedding")
  end
end
