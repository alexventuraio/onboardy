class IngestionService
  CHUNK_SIZE = 2000
  CHUNK_OVERLAP = 200

  def initialize(policy_document)
    @document = policy_document
  end

  def call
    @document.processing!

    chunks = chunk_text(@document.content)
    embeddings = embed_batch(chunks)

    chunks.each_with_index do |chunk_text, index|
      @document.policy_chunks.create!(
        content: chunk_text,
        chunk_index: index,
        embedding: embeddings[index]
      )
    end

    @document.ready!
  rescue => e
    @document.failed!

    Rails.logger.error("Ingestion failed for document #{@document.id}: #{e.message}")

    raise
  end

  private

  def chunk_text(text)
    sentences = text.split(/(?<=[.!?])\s+/)
    chunks = []
    current_chunk = ""

    sentences.each do |sentence|
      if current_chunk.length + sentence.length > CHUNK_SIZE && current_chunk.present?
        chunks << current_chunk.strip
        # Keep overlap by finding sentence boundary near the overlap point
        overlap_text = current_chunk.last(CHUNK_OVERLAP)
        overlap_start = overlap_text.index(/(?<=[.!?])\s+/)
        current_chunk = if overlap_start
          overlap_text[overlap_start..].to_s.strip + " " + sentence
        else
          sentence
        end
      else
        current_chunk += (current_chunk.present? ? " " : "") + sentence
      end
    end

    chunks << current_chunk.strip if current_chunk.present?
    chunks
  end

  def embed_batch(texts)
    client = OpenAI::Client.new

    responses = texts.each_slice(100).flat_map do |batch|
      response = client.embeddings(
        parameters: {
          model: "text-embedding-3-small",
          input: batch
        }
      )

      response.dig("data").map { |d| d["embedding"] }
    end

    responses
  end
end
