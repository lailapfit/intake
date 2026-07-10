class CreateUploads < ActiveRecord::Migration[8.1]
  def change
    create_table :uploads do |t|
      t.json :error_report
      t.string :file_name
      t.string :file_type
      t.integer :inserted_count
      t.string :status
      t.integer :total_rows
      t.integer :updated_count
      t.integer :valid_count

      t.timestamps
    end

    add_index :uploads, :created_at
    add_index :uploads, :file_name
  end
end
