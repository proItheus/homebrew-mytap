cask "fcast-receiver" do
  version "3.0.4"
  sha256 "01f6687e6596262d4df256a0a74523ff77d70abb2d062326f5cfd773a92c6539"

  url "https://dl.fcast.org/receiver/desktop/macos-aarch64/fcast-receiver-#{version}-macos-aarch64.dmg"
  name "fcast-receiver"
  desc "Official fcast receiver"
  homepage "https://fcast.org/"

  livecheck do
    url "https://github.com/futo-org/fcast.git"
    regex(/^desktop-receiver-([\d.]+)$/)
  end

  depends_on :macos

  app "FCast Receiver.app"
end
