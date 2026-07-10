require "rails_helper"

RSpec.describe UpcasedStringType do
  subject(:cast) { described_class.new.cast(input) }

  {
    "" => nil,
    " tx " => "TX",
    "F" => "F",
    "e11.9" => "E11.9",
    nil => nil
  }.each do |raw, expected|
    context "with #{raw.inspect}" do
      let(:input) { raw }

      it { is_expected.to eq expected }
    end
  end
end
