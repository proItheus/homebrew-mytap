cask "metalduck" do
  version "0.1.1"
  sha256 "0b282ddb9042c8a983e3137c81346da2497ee95760e48c0494f717294dfe1d16"

  url "https://github.com/Nycolazs/MetalDuck/releases/download/v#{version}/MetalDuck-macos-arm64.dmg"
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
