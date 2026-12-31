cask "unfeed" do
  version "1.7.0"
  sha256 "b372f1b03edc4909f9f871568bd8d8c06778b1ee867b7dfdfaad2031713cfc02"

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
