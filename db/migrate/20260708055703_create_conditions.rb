class CreateConditions < ActiveRecord::Migration[8.1]
  def change
    create_table :conditions do |t|
      t.boolean :active, default: false, null: false
      t.string :code
      t.string :diagnosis
      t.string :member_id
      t.references :upload, foreign_key: true, null: false

      t.timestamps
    end

    # loose reference to members.member_id (no FK — files may arrive in any order)
    add_index :conditions, :member_id
    # natural key for upsert-on-reload
    add_index :conditions, [:member_id, :code], unique: true
  end
end
