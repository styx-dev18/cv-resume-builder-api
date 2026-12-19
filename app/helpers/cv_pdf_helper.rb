# Formatting used by the PDF template (app/views/cvs/pdf.html.erb).
module CvPdfHelper
  # "02/2025" or "2025-02" -> "Feb 2025". Anything else (e.g. "May 2026",
  # "2021") is free text the user typed and is returned unchanged.
  def cv_date(value)
    text = value.to_s.strip
    month, year =
      case text
      when %r{\A(\d{1,2})[/.-](\d{4})\z} then [ $1.to_i, $2 ]
      when %r{\A(\d{4})[/.-](\d{1,2})\z} then [ $2.to_i, $1 ]
      end
    return text unless month&.between?(1, 12)

    "#{Date::ABBR_MONTHNAMES[month]} #{year}"
  end

  # "Feb 2025 - Present"; drops whichever end is missing.
  def cv_date_range(start_date, end_date, current: false)
    finish = current ? "Present" : cv_date(end_date)
    [ cv_date(start_date), finish ].reject(&:blank?).join(" - ")
  end

  # "https://www.github.com/me/" -> "github.com/me"
  def display_url(url)
    url.to_s.strip.sub(%r{\Ahttps?://}i, "").sub(/\Awww\./i, "").chomp("/")
  end
end
