# Documentation: https://docs.brew.sh/Cask-Cookbook
# PLEASE REMOVE ALL GENERATED COMMENTS BEFORE SUBMITTING YOUR PULL REQUEST!
cask "linguagacha" do
  version "0.156.0"
  sha256 "ea67ad9be412b335faeb51cbbb1e2968bc3b11bc0211547a16fbb3323b793992"

  url "https://github.com/neavo/LinguaGacha/releases/download/MANUAL_BUILD_v#{version}/LinguaGacha_v#{version}_macOS_arm64.dmg"
  name "LinguaGacha"
  desc "All-in-One Translation AGENT Harness"
  homepage "https://github.com/neavo/LinguaGacha"

  livecheck do
    regex(/^.*v([\d.]+)$/)
  end

  depends_on macos: :ventura

  app "LinguaGacha.app"

  postflight_steps do
    run "echo", args: ["Releasing linguagacha from quarantine"], print_stdout: true
    run "/usr/bin/xattr", args: [
      "-dr",
      "com.apple.quarantine",
      "{{appdir}}/LinguaGacha.app",
    ], must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/me.neavo.linguagacha.sfl*",
    "~/Library/Application Support/linguagacha",
    "~/Library/Preferences/me.neavo.linguagacha.plist",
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
