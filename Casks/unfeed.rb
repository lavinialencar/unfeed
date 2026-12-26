cask "unfeed" do
  version "1.6.2"
  sha256 "e5c7d8ddb53a2316ff2557b8482dbecd89cd83b80f31a5acaac15492f1006c5f"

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
