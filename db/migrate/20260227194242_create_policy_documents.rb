class CreatePolicyDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :policy_documents do |t|
      t.string :title, null: false
      t.text :content, null: false
      t.integer :status, default: 0, null: false
      t.integer :chunks_count, default: 0, null: false
      t.timestamps
    end
  end
end
