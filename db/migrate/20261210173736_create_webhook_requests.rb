class CreateWebhookRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :webhook_requests do |t|
      t.references :endpoint, null: false, foreign_key: true, index: false
      t.string :http_method, null: false
      t.jsonb :headers, null: false, default: {}
      t.jsonb :body, null: false, default: {}
      t.string :content_type
      t.string :source_ip

      t.timestamps
    end

    add_index :webhook_requests, [ :endpoint_id, :created_at ], order: { created_at: :desc }, name: "index_webhook_requests_on_endpoint_id_and_created_at"
    add_index :webhook_requests, :body, using: :gin
  end
end
