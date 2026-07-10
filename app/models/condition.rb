class Condition < ApplicationRecord
  # shape check, not a code-existence lookup
  ICD10 = /\A[A-TV-Z][0-9][A-Z0-9](\.[A-Z0-9]{1,4})?\z/

  belongs_to :upload

  validates :code, format: { message: "is not a valid ICD-10 code", with: ICD10 }, presence: true
  validates :diagnosis, :member_id, presence: true
end
