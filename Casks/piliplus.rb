cask "piliplus" do
  version "2.2.2+5791"
  sha256 "2422ba0a94c39bb3b76f9cd0c81bf03612e0bab16d9823cf95971842d2f5380b"

  url "https://github.com/bggRGjQaUbCoE/PiliPlus/releases/latest/download/PiliPlus_macos_#{version}.dmg"
  name "PiliPlus"
  desc "3rd party bilibili client developed with flutter"
  homepage "https://github.com/bggRGjQaUbCoE/PiliPlus"

  livecheck do
    url "https://api.github.com/repos/bggRGjQaUbCoE/PiliPlus/releases/latest"
    strategy :json do |json|
      json["assets"].filter_map do |a|
        a["name"].match(/_macos_(.+)\.dmg$/)&.[](1)
      end.first
    end
  end

  depends_on macos: :monterey

  app "PiliPlus.app"

  postflight_steps do
    run "echo", args: ["Releasing PiliPlus from quarantine"], print_stdout: true
    run "/usr/bin/xattr", args: [
      "-dr",
      "com.apple.quarantine",
      "{{appdir}}/PiliPlus.app",
    ], must_succeed: false
  end

  zap trash: [
    "~/Library/Application Scripts/com.example.piliplus",
    "~/Library/Application Support/com.example.piliplus",
    "~/Library/Caches/com.example.piliplus",
    "~/Library/Containers/com.example.piliplus",
    "~/Library/WebKit/com.example.piliplus",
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
