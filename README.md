# My Favorite dotfiles

## What will be install?
https://ohmyz.sh/

https://github.com/zsh-users/zsh-autosuggestions

https://github.com/junegunn/vim-plug

https://github.com/powerline/fonts

https://spaceship-prompt.sh/

https://github.com/junegunn/fzf

https://github.com/ajeetdsouza/zoxide

https://github.com/sharkdp/bat

https://github.com/sharkdp/fd

## How to install
```
git clone https://github.com/kitlion/dotfiles ~/.dotfiles/

~/.dotfiles/bootstrap.sh
```
Choose 1 -> Wait until completed -> After install completed, press ```Ctrl D``` to Exit

Run again
```
~/.dotfiles/bootstrap.sh
```
Choose 2, 3 and then 4, and 0 to Exit

Final step
```
source .zshrc
```

## Update
```
dot-update
```

## Setting font for your favorite Terminal

### On Mac, Linux
Follow instruction on GitHub

### On Windows
Install one of those font and set that font for your Terminal.
Refer __Roboto Mono for Powerline__

After installed font, update your prefer terminal use new font family

#### iTerm
![Config iTerm](/img/iterm-config.png)

#### Terminal
![Terminal Bash](/img/terminal-config.png)

#### Git Bash
![Config Git Bash](/img/git-bash-config.png)


## Notes for Mac OS
### Brew source
Add into .zshrc
```
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### NVM
No setup needed. `zsh/nvm.zsh` puts the default node on PATH and loads nvm on the first `nvm` call.

Remove any `nvm.sh` lines from `.zshrc` / `.zprofile`, otherwise nvm still loads on every startup.
