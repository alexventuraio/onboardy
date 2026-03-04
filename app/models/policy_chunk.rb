class PolicyChunk < ApplicationRecord
  belongs_to :policy_document, counter_cache: :chunks_count

  has_neighbors :embedding

  validates :content, :chunk_index, presence: true

  scope :search, ->(query_embedding, limit: 5) {
    nearest_neighbors(:embedding, query_embedding, distance: "cosine").limit(limit)
  }
end
