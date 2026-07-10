class Medication < ApplicationRecord
  # hyphenated 5-4-2 NDC — documented choice (see README)
  NDC = /\A\d{4,5}-\d{3,4}-\d{1,2}\z/

  belongs_to :upload

  validates :code, format: { message: "is not a valid NDC code", with: NDC }, presence: true
  validates :medication, :member_id, presence: true
end
