require "rails_helper"

RSpec.describe FlexibleDateType do
  subject(:cast) { described_class.new.cast(input) }

  {
    "" => nil,
    "03/14/1985" => Date.new(1985, 3, 14),
    "12/31/99" => nil, # 2-digit years are ambiguous, not year 99 AD
    "13/45/1985" => nil,
    "1985-03-14" => Date.new(1985, 3, 14),
    "1985-03-14 10:00" => nil, # trailing text is not silently ignored
    "3/5/85" => nil,
    "banana" => nil,
    nil => nil
  }.each do |raw, expected|
    context "with #{raw.inspect}" do
      let(:input) { raw }

      it { is_expected.to eq expected }
    end
  end
end
