# Eric-Jalal/homebrew-tap

Homebrew formulae for my projects.

```sh
brew install eric-jalal/tap/<formula>
```

Homebrew 7 loads formulae only from taps you trust, so the first install asks whether to trust the formula; answer `y`. `brew trust --tap eric-jalal/tap` trusts the whole tap up front.

| Formula | What it is |
|---|---|
| [`zellijchad`](Formula/zellijchad.rb) | [ZellijChad](https://zellijchad.dev): zellij bars that know your branch, your pull request and what every Claude Code session is doing |

## ZellijChad

```sh
brew install eric-jalal/tap/zellijchad
zchad setup
```

Homebrew installs `zchad`, `zchad-state`, `claude-resume`, the plugins and zellij. Homebrew may not write to your home directory, so `zchad setup` does that part: zellij's `config.kdl`, Claude Code's hooks, one line in `~/.zshrc`. Everything it puts there is a link into `$(brew --prefix)/opt/zellijchad`, so `brew upgrade zellijchad` needs no setup again. Run `zchad setup` again when zellij moves to a new minor version, and run `zchad setup --uninstall` before `brew uninstall zellijchad`.

If Homebrew installed your zellij and it is older than 0.46, `brew install` upgrades it, and the new zellij cannot attach to sessions the old one still runs. Finish those first, or use `brew install --ignore-dependencies eric-jalal/tap/zellijchad`.

## A new release

Each formula pins its source tarball and its downloads by sha256. For a new ZellijChad release:

1. Point `url` at the new tag's tarball and the `-0.46` resources at the new release's plugins.
2. Put in the new sums: `curl -fsSL <url> | shasum -a 256`.
3. Open a pull request. CI runs `brew audit --strict`, `brew install`, `brew test` and a full `zchad setup` / `zchad setup --uninstall` on macOS and Linux.
