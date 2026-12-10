class CreateEndpoints < ActiveRecord::Migration[8.1]
  def change
    create_table :endpoints do |t|
      t.string :token, null: false

      t.timestamps
    end
    add_index :endpoints, :token, unique: true
  end
end
