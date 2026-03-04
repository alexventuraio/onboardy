class CreatePolicyChunks < ActiveRecord::Migration[8.1]
  def change
    create_table :policy_chunks do |t|
      t.references :policy_document, null: false, foreign_key: true
      t.text :content, null: false
      t.integer :chunk_index, null: false
      t.vector :embedding, limit: 1536
      t.timestamps
    end

    add_index :policy_chunks, :embedding, using: :hnsw, opclass: :vector_cosine_ops
  end
end
