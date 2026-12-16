cask "stackstatus" do
  version "0.2.1"
  sha256 "e8239620a50b99cfb3a91e144c141c0ab90c5353378bd46f3729165fada7cf83"

  url "https://github.com/richhickson/StackStatus/releases/download/v#{version}/StackStatus.zip"
  name "StackStatus"
  desc "Menubar monitor for vendor status pages that answers them, me, or the internet"
  homepage "https://github.com/richhickson/StackStatus"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"

  app "StackStatus.app"

  zap trash: [
    "~/Library/Containers/com.helpfullyit.stackstatus",
    "~/Library/Preferences/com.helpfullyit.stackstatus.plist",
  ]
end
