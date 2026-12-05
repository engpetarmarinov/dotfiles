cask_args appdir: '/Applications'


brew 'bat'
brew 'gh'
brew 'lazygit'
brew 'lazydocker'
brew 'rg'
brew 'fzf'
brew 'kubectl'
brew 'kubectx'
brew 'k9s'
brew 'jq'
brew 'go'
brew 'nvim'
brew 'htop'
brew 'mactop'
brew 'helm'
brew 'coreutils'
brew 'tlrc'
brew 'asmvik/formulae/skhd'
brew 'zoxide'
brew 'herdr'
brew 'python@3.13'

cask 'ghostty'
cask 'vlc'
cask 'docker-desktop'
#cask 'google-chrome'
cask 'postman'
cask 'rectangle'
cask 'linearmouse'
cask 'visual-studio-code'
cask 'dbeaver-community'

# Karabiner only on machines listed in karabiner/hosts (UK/ISO keyboard)
karabiner_hosts = File.readlines(File.expand_path('~/.dotfiles/karabiner/hosts'), chomp: true)
                      .reject { |l| l.empty? || l.start_with?('#') } rescue []
cask 'karabiner-elements' if karabiner_hosts.include?(`scutil --get LocalHostName 2>/dev/null`.strip)

# VS Code extensions
vscode 'vscodevim.vim'
vscode 'golang.go'
vscode 'anthropic.claude-code'
vscode 'ms-vscode.makefile-tools'
