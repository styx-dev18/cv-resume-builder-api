Grover.configure do |config|
  config.options = {
    format: "A4",
    print_background: true,
    prefer_css_page_size: true,
    wait_until: "networkidle0",
    timeout: 20_000
  }

  # Containers (Docker / Render) run Chromium as a non-root user without the
  # kernel features its sandbox needs, and /dev/shm is small. The Dockerfile
  # sets GROVER_NO_SANDBOX; puppeteer finds the browser via
  # PUPPETEER_EXECUTABLE_PATH.
  if ENV["GROVER_NO_SANDBOX"].present?
    config.options[:launch_args] = %w[--no-sandbox --disable-setuid-sandbox --disable-dev-shm-usage]
  end
end
