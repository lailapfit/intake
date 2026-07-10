class AddUpdatedAtIndexToMembers < ActiveRecord::Migration[8.1]
  # the members list defaults to ORDER BY updated_at, and loaded_since ranges on it
  def change
    add_index :members, :updated_at
  end
end
