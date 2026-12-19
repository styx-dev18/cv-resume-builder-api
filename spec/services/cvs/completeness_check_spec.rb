require "rails_helper"

RSpec.describe Cvs::CompletenessCheck do
  let(:user) { create(:user) }
  let(:cv) { create(:cv, :minimally_complete, user: user) }

  def section(type)
    cv.reload.cv_sections.find_by!(section_type: type)
  end

  def item(type)
    section(type).cv_section_items.first
  end

  describe "a minimally complete CV" do
    it "is complete with no missing entries" do
      result = described_class.call(cv: cv)

      expect(result).to be_complete
      expect(result.missing).to eq([])
    end
  end

  describe "an empty CV" do
    let(:cv) { create(:cv, user: user) }

    it "reports every required section as missing, in REQUIRED_FIELDS order" do
      result = described_class.call(cv: cv)

      expect(result).not_to be_complete
      expect(result.missing.map { |m| m[:section] })
        .to eq(%w[personalInfo experience education skills projects])
      expect(result.missing.map { |m| m[:reason] }).to all(eq("no_items"))
      expect(result.missing.first).to eq(
        section: "personalInfo", fields: %w[fullName email phone], reason: "no_items"
      )
    end
  end

  describe "a section present but missing one required field" do
    it "flags a blank personalInfo email" do
      item("personalInfo").update!(email: "")

      result = described_class.call(cv: cv)

      expect(result.missing).to eq([ { section: "personalInfo", fields: %w[email], reason: "incomplete_item" } ])
    end

    it "treats a whitespace-only value as missing" do
      item("personalInfo").update!(phone: "   ")

      result = described_class.call(cv: cv)

      expect(result.missing).to eq([ { section: "personalInfo", fields: %w[phone], reason: "incomplete_item" } ])
    end

    it "flags a blank experience startDate" do
      item("experience").update!(start_date: "")

      result = described_class.call(cv: cv)

      expect(result.missing).to eq([ { section: "experience", fields: %w[startDate], reason: "incomplete_item" } ])
    end

    it "flags a blank education degree" do
      item("education").update!(degree: "")

      result = described_class.call(cv: cv)

      expect(result.missing).to eq([ { section: "education", fields: %w[degree], reason: "incomplete_item" } ])
    end

    it "flags blank skills text" do
      item("skills").update!(skills_text: "")

      result = described_class.call(cv: cv)

      expect(result.missing).to eq([ { section: "skills", fields: %w[skills], reason: "incomplete_item" } ])
    end

    it "flags a blank project description" do
      item("projects").update!(description: "")

      result = described_class.call(cv: cv)

      expect(result.missing).to eq([ { section: "projects", fields: %w[description], reason: "incomplete_item" } ])
    end
  end

  describe "multiple sections of the same type" do
    it "is satisfied when at least one item across them is complete" do
      item("experience").update!(company: "")
      extra = create(:cv_section, cv: cv, section_type: "experience", title: "More work", position: 5)
      create(:cv_section_item, cv_section: extra, position: 0,
        company: "Globex", job_title: "Lead", start_date: "2022-02")

      result = described_class.call(cv: cv)

      expect(result).to be_complete
    end
  end

  describe "REQUIRED_FIELDS integrity" do
    it "only names keys that exist in the matching CvSectionItem::FIELD_MAP entry" do
      described_class::REQUIRED_FIELDS.each do |section_type, keys|
        expect(keys).to all(be_in(CvSectionItem::FIELD_MAP.fetch(section_type).keys))
      end
    end
  end
end
