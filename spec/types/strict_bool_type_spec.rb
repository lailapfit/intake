require "rails_helper"

RSpec.describe StrictBoolType do
  subject(:cast) { described_class.new.cast(input) }

  {
    "" => false, # assignment: blank Active = false
    "0" => false,
    "1" => true,
    "NO" => false,
    "Yes" => true,
    "false" => false,
    "maybe" => nil, # unparseable — CastIntegrityValidator reports it
    "true" => true,
    nil => false
  }.each do |raw, expected|
    context "with #{raw.inspect}" do
      let(:input) { raw }

      it { is_expected.to eq expected }
    end
  end
end
