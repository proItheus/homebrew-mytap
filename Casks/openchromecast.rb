cask "openchromecast" do
  version "1.0.4"
  sha256 "c5dd49a3530eb919930aa198b8e5f10390c28ef748c07955fcc7d97b8ad087bb"

  url "https://github.com/yukarikaname/openchromecast/releases/download/v#{version}/openchromecast-macos-arm64.app.zip"
  name "openchromecast"
  desc "Chromecast receiver emulator in rust"
  homepage "https://github.com/yukarikaname/openchromecast"

  depends_on :macos

  app "OpenChromecast.app"

  postflight do
    @cask.artifacts.each do |artifact|
      target = artifact.respond_to?(:target) ? artifact.target : nil
      next unless target&.to_s&.end_with?(".app")

      system_command "/usr/bin/xattr",
                     args: ["-dr", "com.apple.quarantine", target.to_s],
                     sudo: false
    rescue
      nil
    end
  end

  caveats do
    source = @cask.tap&.path&.join("Casks", "openchromecast.rb")
    <<~EOS
      This cask strips the macOS quarantine attribute from the
      installed app, bypassing Gatekeeper. This poses a security
      risk — it should only be used if you trust the maintainer
      of the proitheus/mytap tap or have personally reviewed the
      cask source at:
        #{source || "the tap's Casks/#{token}.rb"}
    EOS
  end
end
