toolset = ENV.fetch("HOMEBREW_REVAMPED_TOOLSET", "all")

brew "bats-core"
brew "tmux"
brew "fzf"

unless toolset == "native"
  brew "bash"
  brew "zsh"
end

if %w[all homebrew].include?(toolset)
  brew "coreutils"
  brew "findutils"
  brew "gnu-sed"
  brew "gawk"
  brew "grep"
  brew "diffutils", link: false
end

if %w[all uutils].include?(toolset)
  brew "uutils-coreutils"
  brew "uutils-diffutils"
  brew "uutils-findutils"
end

unless ENV.key?("CI")
  brew "shfmt"
  brew "shellcheck"
  brew "markdownlint-cli2"
  brew "checkmake"
  brew "yamllint"
  brew "actionlint"
  brew "jq"
end
