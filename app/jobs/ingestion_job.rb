class IngestionJob < ApplicationJob
  queue_as :default

  def perform(policy_document_id)
    document = PolicyDocument.find(policy_document_id)

    IngestionService.new(document).call
  end
end
