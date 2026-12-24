cask "unfeed" do
  version "1.3.0"
  sha256 "91ebcfc9222490d95dd1126df80e76202e89d3886d8577cef15eeff0bd65de83"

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
