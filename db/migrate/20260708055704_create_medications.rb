class CreateMedications < ActiveRecord::Migration[8.1]
  def change
    create_table :medications do |t|
      t.string :code
      t.string :dosage
      t.string :frequency
      t.string :medication
      t.string :member_id
      t.string :route
      t.references :upload, foreign_key: true, null: false

      t.timestamps
    end

    # loose reference to members.member_id (no FK — files may arrive in any order)
    add_index :medications, :member_id
    # natural key for upsert-on-reload
    add_index :medications, [:member_id, :code], unique: true
  end
end
