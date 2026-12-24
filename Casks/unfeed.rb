cask "unfeed" do
  version "1.2.0"
  sha256 "18009008479edb7ab44acc82033dcb92445f8ff8d93b665d6ee6723adf1d8b89"

  url "https://github.com/lavinialencar/unfeed/releases/download/v#{version}/Unfeed-#{version}.zip"
  name "Unfeed"
  desc "Quiet native YouTube app"
  homepage "https://github.com/lavinialencar/unfeed"

  depends_on macos: :ventura

  app "Unfeed.app"

  zap trash: [
    "~/Library/Caches/io.github.lavinialencar.unfeed",
    "~/Library/HTTPStorages/io.github.lavinialencar.unfeed",
    "~/Library/Preferences/io.github.lavinialencar.unfeed.plist",
    "~/Library/WebKit/io.github.lavinialencar.unfeed",
  ]
end
