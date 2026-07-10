require "rails_helper"

RSpec.describe StrippedStringType do
  subject(:cast) { described_class.new.cast(input) }

  {
    "" => nil,
    "   " => nil,
    " Jane " => "Jane",
    "Jane" => "Jane",
    nil => nil
  }.each do |raw, expected|
    context "with #{raw.inspect}" do
      let(:input) { raw }

      it { is_expected.to eq expected }
    end
  end
end
