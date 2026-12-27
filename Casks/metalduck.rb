cask "metalduck" do
  version "1.3.3"
  sha256 "ede9347ace5f7d7baf35cd9ff071a2bda6450f039d5406ccb89eac5ed05bdb55"

  url "https://github.com/Nycolazs/MetalDuck/releases/download/v#{version}/MetalDuck-#{version}.dmg"
  name "Metalduck"
  desc "Experimental real-time scaler inspired by Lossless Scaling, using metal"
  homepage "https://github.com/Nycolazs/MetalDuck"

  depends_on macos: :sequoia

  app "MetalDuck.app"

  postflight_steps do
    run "echo", args: ["Releasing metalduck from quarantine"], print_stdout: true
    run "/usr/bin/xattr", args: [
      "-dr",
      "com.apple.quarantine",
      "{{appdir}}/Metalduck.app",
    ], must_succeed: false
  end

  zap trash: "~/Library/Application Support/CrashReporter/MetalDuck_*.plist"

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
