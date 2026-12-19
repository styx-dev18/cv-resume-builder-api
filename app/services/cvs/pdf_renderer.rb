module Cvs
  # Renders a Cv to a PDF: an ERB template (app/views/cvs/pdf.html.erb) lays
  # out a compact one-column resume, and Grover (headless Chromium) turns the
  # resulting HTML into a PDF. The template uses system fonts (Liberation Sans
  # in the Docker image), so rendering needs no network access.
  class PdfRenderer
    def self.call(...)
      new(...).call
    end

    def initialize(cv:)
      @cv = cv
    end

    def call
      Grover.new(html).to_pdf
    end

    private

    attr_reader :cv

    def html
      Cvs::PdfRenderController.render(
        template: "cvs/pdf",
        layout: false,
        assigns: { cv: cv }
      )
    end
  end
end
