require "rails_helper"

RSpec.describe CvPdfHelper, type: :helper do
  describe "#cv_date" do
    it "formats MM/YYYY and YYYY-MM as an abbreviated month" do
      expect(helper.cv_date("02/2025")).to eq("Feb 2025")
      expect(helper.cv_date("2/2025")).to eq("Feb 2025")
      expect(helper.cv_date("2020-01")).to eq("Jan 2020")
    end

    it "returns free text and invalid months unchanged" do
      expect(helper.cv_date("May 2026")).to eq("May 2026")
      expect(helper.cv_date("2021")).to eq("2021")
      expect(helper.cv_date("13/2025")).to eq("13/2025")
      expect(helper.cv_date(nil)).to eq("")
    end
  end

  describe "#cv_date_range" do
    it "joins both ends with a hyphen" do
      expect(helper.cv_date_range("10/2021", "07/2025")).to eq("Oct 2021 - Jul 2025")
    end

    it "shows Present for a current role, ignoring the end date" do
      expect(helper.cv_date_range("02/2025", "03/2026", current: true)).to eq("Feb 2025 - Present")
    end

    it "drops a missing end instead of leaving a dangling separator" do
      expect(helper.cv_date_range("", "07/2025")).to eq("Jul 2025")
      expect(helper.cv_date_range("10/2021", "")).to eq("Oct 2021")
      expect(helper.cv_date_range("", "")).to eq("")
    end
  end

  describe "#display_url" do
    it "strips the scheme, www and a trailing slash" do
      expect(helper.display_url("https://www.github.com/styx-dev18/")).to eq("github.com/styx-dev18")
      expect(helper.display_url("github.com/styx-dev18")).to eq("github.com/styx-dev18")
    end
  end
end
