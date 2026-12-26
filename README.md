# Restaurar meu terminal

Recupera o estilo do terminal num Mac novo (Apple Silicon): Ghostty, prompt do zsh e statusline do Claude Code. Copia só esses arquivos. Aplicar o repo inteiro com chezmoi também instala os programas e as configs do autor original.

1. Instale o [Homebrew](https://brew.sh/), o Ghostty e a fonte:

   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile
   eval "$(/opt/homebrew/bin/brew shellenv zsh)"
   brew install --cask ghostty font-plemol-jp-nf
   ```

2. Clone o repo:

   ```sh
   git clone https://github.com/R1QU3/my-agents-terminal-dotfiles.git ~/my-agents-terminal-dotfiles
   cd ~/my-agents-terminal-dotfiles
   ```

3. Instale o Oh My Zsh, os plugins e o tema Spaceship:

   ```sh
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
   Z=~/.oh-my-zsh/custom
   git clone https://github.com/zsh-users/zsh-autosuggestions $Z/plugins/zsh-autosuggestions
   git clone https://github.com/zsh-users/zsh-syntax-highlighting $Z/plugins/zsh-syntax-highlighting
   git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt $Z/themes/spaceship-prompt
   ln -s $Z/themes/spaceship-prompt/spaceship.zsh-theme $Z/themes/spaceship.zsh-theme
   ```

4. Copie as configs (sobrescreve as que já existirem):

   ```sh
   mkdir -p ~/.config ~/.claude
   cp -R dot_config/ghostty ~/.config/
   cp dot_zshrc ~/.zshrc
   cp dot_spaceshiprc.zsh ~/.spaceshiprc.zsh
   cp dot_claude/executable_statusline.sh ~/.claude/statusline.sh
   chmod +x ~/.claude/statusline.sh
   ```

5. Ligue a statusline em `~/.claude/settings.json`:

   ```json
   {
     "statusLine": { "type": "command", "command": "~/.claude/statusline.sh" }
   }
   ```

6. Abra o Ghostty e libere-o em Ajustes do Sistema > Privacidade e Segurança > Acessibilidade, para o terminal suspenso (`Ctrl+'`) funcionar em qualquer app.

O `.zshrc` também carrega ferramentas que não são instaladas aqui (nvm, Bun, Android SDK e outras). Sem elas, o terminal pode mostrar um aviso ao abrir, mas o visual funciona.

Os arquivos do repo são cópias: ao mudar uma config na máquina, copie para cá também.

---

![nvim screenshot](./images/screenshot-neovim.png)

# Takuya's dotfiles

**Warning**: Don’t blindly use my settings unless you know what that entails. Use at your own risk!

### Looking for an AI-native tech notes app?

Check out my app called [Inkdrop](https://www.inkdrop.app/)

[![Inkdrop](./images/screenshot-inkdrop.jpg)](https://www.inkdrop.app/)

## Contents

Managed with [chezmoi](https://www.chezmoi.io/).

- Neovim config
- [herdr](https://herdr.dev/) config (terminal workspace manager for AI agents)
- tmux config
- Ghostty config
- git and lazygit config
- fish config
- PowerShell config
- Homebrew, apt, Scoop and winget package lists

## Neovim setup

### Requirements

- Neovim >= **0.12** (plugins are managed with the built-in `vim.pack`)
- Git
- [lazygit](https://github.com/jesseduffield/lazygit) **_(optional)_**
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) and a **C** compiler for `nvim-treesitter`
- for the [snacks.nvim](https://github.com/folke/snacks.nvim) picker:
  - **live grep**: [ripgrep](https://github.com/BurntSushi/ripgrep)
  - **find files**: [fd](https://github.com/sharkdp/fd)
- a terminal that supports true color and _undercurl_, such as [Ghostty](https://ghostty.org/)
- [Solarized Osaka](https://github.com/craftzdog/solarized-osaka.nvim)

## Terminal setup

- [Ghostty](https://ghostty.org/) - Terminal emulator
- [herdr](https://herdr.dev/) - Workspace manager for running AI coding agents side by side, with tmux-style keybindings (prefix `ctrl+t`)
- [tmux](https://github.com/tmux/tmux) - Terminal multiplexer

### Fonts

Installed as Homebrew casks from the `Brewfile`:

- [PlemolJP](https://github.com/yuru7/PlemolJP) (`PlemolJP Console NF`) - A mix of IBM Plex Mono and IBM Plex Sans JP
- [BlexMono Nerd Font](https://github.com/ryanoasis/nerd-fonts)

## Shell setup (macOS & Linux)

- [Fish shell](https://fishshell.com/)
- [Fisher](https://github.com/jorgebucaran/fisher) - Plugin manager
- [Tide](https://github.com/IlanCosman/tide) - Shell theme
- [z for fish](https://github.com/jethrokuan/z) - Directory jumping
- [Eza](https://github.com/eza-community/eza) - `ls` replacement
- [ghq](https://github.com/x-motemen/ghq) - Local Git repository organizer
- [fzf](https://github.com/PatrickF1/fzf.fish) - Interactive filtering

## PowerShell setup (Windows)

- [Scoop](https://scoop.sh/) - A command-line installer
- [Git for Windows](https://gitforwindows.org/)
- [Oh My Posh](https://ohmyposh.dev/) - Prompt theme engine
- [Terminal Icons](https://github.com/devblackops/Terminal-Icons) - Folder and file icons
- [PSReadLine](https://docs.microsoft.com/en-us/powershell/module/psreadline/) - Cmdlets for customizing the editing environment, used for autocompletion
- [z](https://www.powershellgallery.com/packages/z) - Directory jumper
- [PSFzf](https://github.com/kelleyma49/PSFzf) - Fuzzy finder

## How to use

Watch my video tutorials:

1. [My Neovim setup](https://www.youtube.com/watch?v=fFHlfbKVi30)
   - [Article version](https://www.devas.life/effective-neovim-setup-for-web-development-towards-2024/)
1. [My dev workflow using tmux and vim](https://www.youtube.com/watch?v=sSOfr2MtRU8&list=PLxQA0uNgQDCICMRwlOzWAZBPL05XBC_br&index=10)
1. [A productive command-line Git workflow for indie app developers](https://www.youtube.com/watch?v=qKpY7t5m35k&list=PLxQA0uNgQDCICMRwlOzWAZBPL05XBC_br&index=4)
   - [Blogpost](https://dev.to/craftzdog/a-productive-command-line-git-workflow-for-indie-app-developers-k7d)
1. [My Fish shell workflow for coding](https://www.youtube.com/watch?v=KKxhf50FIPI)
1. [How to set up PowerShell prompt with Oh My Posh on Windows 11](https://www.youtube.com/watch?v=5-aK2_WwrmM)

## About me

- [@inkdrop_app on X](https://twitter.com/inkdrop_app)
- [Newsletters](https://www.devas.life/)
- [My product: Inkdrop - Markdown note-taking app](https://www.inkdrop.app/)
