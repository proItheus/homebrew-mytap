cask "shiru" do
  version "6.10.1"
  sha256 "a083c9ceb9a840aacd75fcb9cb03851aa6f11469860b851029747c8f880c421d"

  url "https://github.com/RockinChaos/Shiru/releases/download/v#{version}/mac-Shiru-v#{version}.dmg"
  name "shiru"
  desc "Feature-rich anime library manager using torrent, with full mobile support"
  homepage "https://shiru.app/"

  livecheck do
    url "https://github.com/RockinChaos/shiru/releases/latest/download/latest-mac.yml"
    strategy :electron_builder
  end

  depends_on macos: :ventura

  app "Shiru.app"

  postflight_steps do
    run "echo", args: ["Releasing shiru from quarantine"], print_stdout: true
    run "/usr/bin/xattr", args: [
      "-dr",
      "com.apple.quarantine",
      "{{appdir}}/Shiru.app",
    ]
  end

  zap trash: [
    "~/Library/Application Support/shiru",
    "~/Library/HTTPStorages/com.github.rockinchaos.shiru",
    "~/Library/Logs/shiru",
    "~/Library/Preferences/com.github.rockinchaos.shiru.plist",
  ]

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
