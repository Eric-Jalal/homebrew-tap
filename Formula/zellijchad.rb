class Zellijchad < Formula
  desc "Zellij bars that know git, GitHub and what your Claude Code agents are doing"
  homepage "https://zellijchad.dev"
  url "https://github.com/Eric-Jalal/ZellijChad/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "664a370e065ed2a9f8aa24639779f3969b93d1aa2dc8aa2074563276da879aea"
  license "MIT"
  head "https://github.com/Eric-Jalal/ZellijChad.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "zellij"

  PLUGINS = %w[status-bar tab-bar zc-helper].freeze

  # A zellij plugin runs only on the zellij it was built for. The bars for zellij 0.46 come with
  # this release, the bars for zellij 0.42 with ZellijChad 0.3.1; `zchad setup` links the ones
  # that fit the zellij it finds.
  resource "status-bar-0.46" do
    url "https://github.com/Eric-Jalal/ZellijChad/releases/download/v0.4.1/status-bar.wasm"
    sha256 "c437d23ec57b123d258c014f2742abd4b5e3dec81cff3412b23313e84a52b06e"
  end

  resource "tab-bar-0.46" do
    url "https://github.com/Eric-Jalal/ZellijChad/releases/download/v0.4.1/tab-bar.wasm"
    sha256 "d4c476d0137758b134b86163e8c4b9d9e45a81e679d0396bea11c264742479c7"
  end

  resource "zc-helper-0.46" do
    url "https://github.com/Eric-Jalal/ZellijChad/releases/download/v0.4.1/zc-helper.wasm"
    sha256 "44d3ecf52494abe2c7848b92f334f660775afe841fd6affd5de8654d40200a99"
  end

  resource "status-bar-0.42" do
    url "https://github.com/Eric-Jalal/ZellijChad/releases/download/v0.3.1/status-bar.wasm"
    sha256 "ffbeaa57c25bceff84433f56e04f22552cd4d9bfbc27e23c22e5cf39bf8256a4"
  end

  resource "tab-bar-0.42" do
    url "https://github.com/Eric-Jalal/ZellijChad/releases/download/v0.3.1/tab-bar.wasm"
    sha256 "a5518c6ed2b2229ef4d1fbf894ce69049bb1cb40be166acdf2cd1af1bbf5a165"
  end

  resource "zc-helper-0.42" do
    url "https://github.com/Eric-Jalal/ZellijChad/releases/download/v0.3.1/zc-helper.wasm"
    sha256 "96e35f2623449d5b969892ada1c5cb3ddaee86e0a299f0bd4396d5b6ee544775"
  end

  def install
    libexec.install "bin", "install", "shell", "install.sh", "config.example.ini"
    %w[0.46 0.42].each do |zellij|
      PLUGINS.each do |plugin|
        resource("#{plugin}-#{zellij}").stage { (libexec/"prebuilt/zellij-#{zellij}").install "#{plugin}.wasm" }
      end
    end
    # install.sh links everything to this path, which outlives upgrades (see "packaged" there)
    (libexec/"packaged").write <<~EOS
      PACKAGED_BY=homebrew
      PACKAGED_ROOT=#{opt_libexec}
    EOS
    bin.install_symlink libexec/"bin/zchad", libexec/"bin/zchad-state", libexec/"bin/claude-resume"
  end

  def caveats
    <<~EOS
      To wire ZellijChad into zellij, Claude Code and zsh for your user, run:
        zchad setup
      It links everything to #{opt_libexec}, so upgrades need no setup again.
      Run `zchad setup --uninstall` before `brew uninstall zellijchad`.
    EOS
  end

  test do
    assert_match "ZellijChad", shell_output("#{bin}/zchad --help")
    assert_match "zchad setup", shell_output("#{libexec}/install.sh --help")
    assert_match "PACKAGED_ROOT=#{opt_libexec}", (libexec/"packaged").read
    %w[0.46 0.42].each do |zellij|
      PLUGINS.each do |plugin|
        assert_equal "\0asm", File.binread(libexec/"prebuilt/zellij-#{zellij}/#{plugin}.wasm", 4)
      end
    end
  end
end
