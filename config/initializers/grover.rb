Grover.configure do |config|
  config.options = {
    format: "A4",
    print_background: true,
    prefer_css_page_size: true,
    # The PDF template is self-contained (fonts are inlined as data URIs, no
    # images or external links), so there is no network activity to wait for:
    # "load" is enough, and avoids networkidle0's extra 500 ms idle window.
    # Puppeteer's page.pdf still waits for document.fonts.ready.
    wait_until: "load",
    timeout: 20_000
  }

  # Containers (Docker / Render) run Chromium as a non-root user without the
  # kernel features its sandbox needs, and /dev/shm is small. The Dockerfile
  # sets GROVER_NO_SANDBOX; puppeteer finds the browser via
  # PUPPETEER_EXECUTABLE_PATH.
  #
  # The rest trims Chromium's memory and startup cost so it fits next to Rails
  # on a small instance (Render free: 512 MB, 0.1 CPU): no zygote/GPU helper
  # processes, one renderer, and none of the background services a headless
  # one-page print job never uses.
  if ENV["GROVER_NO_SANDBOX"].present?
    config.options[:launch_args] = %w[
      --no-sandbox
      --disable-setuid-sandbox
      --disable-dev-shm-usage
      --no-zygote
      --disable-gpu
      --disable-extensions
      --disable-background-networking
      --disable-background-timer-throttling
      --disable-component-update
      --disable-default-apps
      --disable-sync
      --disable-features=Translate,MediaRouter,OptimizationHints
      --metrics-recording-only
      --mute-audio
      --no-first-run
      --renderer-process-limit=1
    ]
  end
end
