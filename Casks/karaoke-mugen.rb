cask "karaoke-mugen" do
  version "10.0.13"
  sha256 "83c8748c5029994d08ae2c8e8b5a3314130922b41401ad057596ba3820e68d78"

  url "https://mugen.karaokes.moe/downloads/Karaoke%20Mugen-#{version}-mac-arm64.dmg"
  name "karaoke_mugen"
  desc "Playlist manager and player for video and audio karaoke"
  homepage "https://mugen.karaokes.moe/en/"

  livecheck do
    url "https://gitlab.com/karaokemugen/code/karaokemugen-app.git"
  end

  depends_on macos: :ventura

  app "Karaoke Mugen.app"

  postflight_steps do
    run "echo", args: ["Releasing karaoke_mugen from quarantine"], print_stdout: true
    run "/usr/bin/xattr", args: [
      "-dr",
      "com.apple.quarantine",
      "{{appdir}}/Karaoke Mugen.app",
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
