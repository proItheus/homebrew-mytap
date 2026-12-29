cask "openchromecast" do
  version "1.3.1"
  sha256 "0104000603366e2bda531a0894c36e2e64ce247a3810370f7f13843633ff520b"

  url "https://github.com/yukarikaname/openchromecast/releases/download/v#{version}/openchromecast-macos-arm64.app.zip"
  name "openchromecast"
  desc "Chromecast receiver emulator in rust"
  homepage "https://github.com/yukarikaname/openchromecast"

  depends_on macos: :monterey

  app "OpenChromecast.app"

  postflight_steps do
    run "echo", args: ["Releasing openchromecast from quarantine"], print_stdout: true
    run "/usr/bin/xattr", args: [
      "-dr",
      "com.apple.quarantine",
      "{{appdir}}/OpenChromecast.app",
    ], must_succeed: false
  end

  caveats do
    source = @cask.tap&.path&.join("Casks", "#{token}.rb")
    source ||= "the tap's Casks/#{token}.rb"
    <<~EOS
      This cask strips the macOS quarantine attribute from the
      installed app, bypassing Gatekeeper. This poses a security
      risk — it should only be used if you trust the maintainer
      of the proitheus/mytap tap or have personally reviewed the
      cask source at:
        #{source}
    EOS
  end
end
