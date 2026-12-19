module Cvs
  # Decides whether a CV has the minimum content required to be exported to
  # PDF (see Api::V1::CvsController#pdf). Read-only: walks the already
  # eager-loaded cv_sections -> cv_section_items graph, issuing no queries and
  # making no writes.
  #
  # This is an export policy, not an ActiveRecord validation, so it lives here
  # rather than on the model. The field keys are the frontend's camelCase JSON
  # keys -- the same vocabulary as CvSectionItem::FIELD_MAP / #as_json_fields.
  class CompletenessCheck
    REQUIRED_FIELDS = {
      "personalInfo" => %w[fullName email phone],
      "experience"   => %w[company position startDate],
      "education"    => %w[school degree startDate],
      "skills"       => %w[category skills],
      "projects"     => %w[name description]
    }.freeze

    Result = Data.define(:missing) do
      def complete?
        missing.empty?
      end
    end

    def self.call(...)
      new(...).call
    end

    def initialize(cv:)
      @cv = cv
    end

    def call
      missing = REQUIRED_FIELDS.keys.filter_map { |section_type| shortfall_for(section_type) }
      Result.new(missing: missing)
    end

    private

    attr_reader :cv

    # nil when the section type is satisfied (at least one item has every
    # required field present), otherwise a { section:, fields:, reason: } hash.
    def shortfall_for(section_type)
      required = REQUIRED_FIELDS.fetch(section_type)
      items = items_for(section_type)

      return entry(section_type, required, "no_items") if items.empty?

      per_item_missing = items.map { |item| missing_fields(item, required) }
      return nil if per_item_missing.any?(&:empty?)

      entry(section_type, per_item_missing.min_by(&:size), "incomplete_item")
    end

    def items_for(section_type)
      cv.cv_sections
        .select { |section| section.section_type == section_type }
        .flat_map(&:cv_section_items)
    end

    def missing_fields(item, required)
      fields = item.as_json_fields
      required.reject { |key| fields[key].to_s.strip.present? }
    end

    def entry(section_type, fields, reason)
      { section: section_type, fields: Array(fields), reason: reason }
    end
  end
end
