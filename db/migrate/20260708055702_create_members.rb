class CreateMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :members do |t|
      t.string :address1
      t.string :address2
      t.string :city
      t.date :dob
      t.string :email
      t.string :first_name
      t.string :gender
      t.string :language
      t.string :last_name
      t.string :member_id
      t.string :phone
      t.string :state
      t.string :zip
      t.references :upload, foreign_key: true, null: false

      t.timestamps
    end

    # identity-tuple dedup lookups (all four columns always queried together;
    # names are normalized in Ruby — see Ingest::Loaders::Members)
    add_index :members, [:dob, :first_name, :gender, :last_name]
    add_index :members, :member_id, unique: true
    add_index :members, :state
  end
end
