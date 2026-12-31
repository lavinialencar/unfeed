cask "unfeed" do
  version "1.8.0"
  sha256 "555b07bf61e6ad7387f7fc2eb21a2fe28784ce2d386abfb5dee73262f4cd9ecb"

  url "https://github.com/lavinialencar/unfeed/releases/download/v#{version}/Unfeed-#{version}.zip"
  name "Unfeed"
  desc "Quiet native YouTube app"
  homepage "https://github.com/lavinialencar/unfeed"

  auto_updates true
  depends_on macos: :ventura

  app "Unfeed.app"

  zap trash: [
    "~/Library/Caches/io.github.lavinialencar.unfeed",
    "~/Library/HTTPStorages/io.github.lavinialencar.unfeed",
    "~/Library/Preferences/io.github.lavinialencar.unfeed.plist",
    "~/Library/WebKit/io.github.lavinialencar.unfeed",
  ]
end
