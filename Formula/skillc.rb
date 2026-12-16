class Skillc < Formula
  desc "Compile YAML specifications into validated Claude Code skills"
  homepage "https://github.com/vickcoo/skillc"
  version "0.1.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/vickcoo/skillc/releases/download/v#{version}/skillc-darwin-arm64", using: :nounzip
      sha256 "8ce4008622d3ea301dfd413cb2504ffbc2d3156873d8e1b34c574362034b2af6"
    else
      url "https://github.com/vickcoo/skillc/releases/download/v#{version}/skillc-darwin-x64", using: :nounzip
      sha256 "b577db32b838a5a5288c3eaa06e639e0aedf9e90ebf78e830679512b78e4994e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/vickcoo/skillc/releases/download/v#{version}/skillc-linux-arm64", using: :nounzip
      sha256 "31a3be50e9c852096655d7f9e59f78eaf74e891a6058b705b6b5a115b427db69"
    else
      url "https://github.com/vickcoo/skillc/releases/download/v#{version}/skillc-linux-x64", using: :nounzip
      sha256 "cad44c7c0300f5cad37214ff068817b43cea0a502120d4120ac66613d00694e3"
    end
  end

  def install
    bin.install Dir["skillc-*"].fetch(0) => "skillc"
  end

  test do
    assert_match "Usage: skillc", shell_output("#{bin}/skillc --help")
    assert_match "step-single-goal", shell_output("#{bin}/skillc rules")
  end
end
