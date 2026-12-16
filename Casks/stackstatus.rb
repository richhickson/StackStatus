cask "stackstatus" do
  version "0.2.0"
  sha256 "62f266970d955877d0097474d17e512d696c19ca7aa59f1c99b07ad22599df3b"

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
