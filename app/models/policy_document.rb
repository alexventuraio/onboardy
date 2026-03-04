class PolicyDocument < ApplicationRecord
  has_many :policy_chunks, dependent: :destroy

  enum :status, {
    pending: 0,
    processing: 1,
    ready: 2,
    failed: 3
  }

  validates :title, :content, presence: true

  after_create_commit :enqueue_ingestion

  private

  def enqueue_ingestion
    IngestionJob.perform_later(id)
  end
end
