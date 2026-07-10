require "rails_helper"

RSpec.describe UploadsHelper, type: :helper do
  describe "#upload_status_classes" do
    subject(:classes) { helper.upload_status_classes(status) }

    # coverage, not colors — asserting literal Tailwind strings would just rot
    Upload.statuses.keys.each do |known_status|
      context "with #{known_status}" do
        let(:status) { known_status }

        it { is_expected.to be_present }
      end
    end

    context "with an unknown status" do
      let(:status) { "bogus" }

      it "raises instead of rendering an unstyled badge" do
        expect { classes }.to raise_error(KeyError)
      end
    end
  end
end
