#! /bin/bash

DF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIM_FILE="/.vimrc"
VIM_CONFIG=$HOME$VIM_FILE
ZSH_FILE="/.zshrc"
ZSH_FILE_LOCAL=$HOME"/.zshrc.local"

progress()
{
    i=0;limit=20;char="=="
    if [ "$1" != "" ]; then
        limit=$1
    fi
    if [ "$2" != "" ]; then
        char=$2
    fi
    until [ "$i" == "$limit" ]; do
        printf $char
        i=$((i+1))
        sleep 0.03
    done
    echo ""
}

send_message()
{
    local message="Working..."
    if [ "$1" != "" ]; then
        message=$1
    fi
    echo $message
    progress
}

# Change default SHELL
install_zsh()
{
    if [[ ! $(grep /zsh$ /etc/shells) ]]; then
        send_message "Start installing Zsh."
        if command -v apt-get > /dev/null; then
            sudo apt-get install -y zsh
        elif command -v brew > /dev/null; then
            brew install zsh
        elif command -v yum > /dev/null; then
            sudo yum install -y zsh
        else
            echo "No supported package manager found (apt-get, brew, yum)." >&2
            return 1
        fi || { echo "Failed to install Zsh." >&2; return 1; }
        send_message "Zsh installed successfully"
    else
        send_message "Zsh are installed already."
    fi
}

change_shell()
{
    install_zsh || return 1
    if [[ $SHELL != $(which zsh) ]]; then
        chsh -s $(which zsh) $(whoami)
        send_message "Zsh is default shell now. Exit and open your terminal again."
        sleep 2
    else
        send_message "Your current shell is Zsh already. Nothing changes."
    fi
}

install_ohmyzsh() {
    install_zsh || return 1
    sleep 2
    clear
    if [[ ! -d ~/.oh-my-zsh ]]; then
        send_message "Start installing Oh-My-Zsh..."
        $(which bash) -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    fi
}

install_ohmyzsh_conf()
{
    if [[ -f ~/.zshrc ]]; then
        # if [[ -L "$ZSH_FILE_LOCAL" ]]; then # Symbolic link
        #     unlink $ZSH_FILE_LOCAL
        #     ln -s ${DF}$ZSH_FILE $ZSH_FILE_LOCAL
        # else
        #     ln -s ${DF}$ZSH_FILE $ZSH_FILE_LOCAL
        # fi
        # Configurations
        send_message "Start settings configurations for Oh-My-Zsh..."
        CONFIG_LIST=(
            "[[ -f ~/.dotfiles/.zshrc ]] && source ~/.dotfiles/.zshrc"
            "ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=22'"
            "PROMPT=\"%F{cyan}%n@%m%f \${PROMPT}\""
        )
        i=0
        while [ "${CONFIG_LIST[i]}" != "" ]; do
            CONFIG=${CONFIG_LIST[i]}
            if (( ! $(cat ~/.zshrc | grep "$CONFIG" | wc -l) > 0 ))
            then
                echo $CONFIG >> ~/.zshrc
            fi
            i=$((i+1))
        done
        # Change theme
        # sed -i -e "s/ZSH_THEME=\".*\"/ZSH_THEME=\"spaceship\"/g" ~/.zshrc
        send_message "Configurations installed successfully."

        # Plugins
        send_message "Install additional plugins..."
        if [[ ! -d ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions ]]; then
            git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
        fi
        if [[ ! -d ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting ]]; then
            git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
        fi

        # Install & config spaceship-prompt
        if [[ ! -d ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/themes/spaceship-prompt ]]; then
            git clone https://github.com/spaceship-prompt/spaceship-prompt.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/themes/spaceship-prompt --depth=1
            ln -s ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/themes/spaceship-prompt/spaceship.zsh-theme ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/themes/spaceship.zsh-theme
            ln -s ~/.dotfiles/zsh/spaceship.zsh $HOME/.config/spaceship.zsh
        fi

        send_message "Updating plugins list..."
        plugins="git rsync zsh-autosuggestions zsh-syntax-highlighting"
        sed -i -e "s/plugins=(.*)/plugins=($plugins)/g" ~/.zshrc
        send_message "Finished updating plugins list."
        sleep 2
    fi
    cp ~/.dotfiles/zsh/custom/themes/bullet-train.zsh-theme ~/.oh-my-zsh/custom/themes/
}

vim_folder()
{
    [[ ! -d ~/.vim/backups ]] && mkdir -p ~/.vim/backups
    [[ ! -d ~/.vim/swaps ]] && mkdir -p ~/.vim/swaps
    [[ ! -d ~/.vim/undo ]] && mkdir -p ~/.vim/undo
    [[ ! -d ~/.vim/colors ]] && mkdir -p ~/.vim/colors
    send_message "VIM's temporary folder are created."
    cp ~/.dotfiles/vim/colors/monokai.vim ~/.vim/colors/
}

install_vim_conf()
{
    if [[ -L "$VIM_CONFIG" ]]; then # Symbolic link
        unlink $VIM_CONFIG
        ln -s ${DF}$VIM_FILE $VIM_CONFIG
    elif [[ -f $VIM_CONFIG ]]; then # Already exists, backup current, make link to .dotfiles config
        mv $VIM_CONFIG $VIM_CONFIG".bk"
        ln -s ${DF}$VIM_FILE $VIM_CONFIG
    else
        ln -s ${DF}$VIM_FILE $VIM_CONFIG
    fi
    send_message "VIM configurations installed successfully."
}

install_vim_plug()
{
    if [[ ! -f ~/.vim/autoload/plug.vim ]]; then
        $(which curl) -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    fi
    send_message "Start installing VIM's Plugin..."
    $(which vim) -u ~/.vimrc -i NONE -c "PlugInstall" -c "qa"
}

install_tmux_conf()
{
    local source="$DF/.tmux.conf" target="$HOME/.tmux.conf"
    if [[ -L "$target" ]]; then # Symbolic link
        unlink "$target"
    elif [[ -e "$target" ]]; then # Already exists, keep a dated backup
        mv "$target" "$target.bk-$(date +%Y%m%d%H%M%S)" || return 1
    fi
    ln -s "$source" "$target" || return 1
    send_message "Tmux configurations installed successfully."
}

install_fonts()
{
    local font_dir
    font_dir="$(mktemp -d)" || return 1
    if git clone https://github.com/powerline/fonts.git --depth=1 "$font_dir"; then
        (cd "$font_dir" && ./install.sh)
    else
        echo "Failed to download Powerline fonts." >&2
    fi
    rm -rf "$font_dir"
}

install_fzf()
{
    if [[ ! -d ~/.fzf ]]; then
        git clone --depth=1 https://github.com/junegunn/fzf.git ~/.fzf || return 1
    fi
    # Binary only: shell integration lives in zsh/fzf.zsh
    ~/.fzf/install --bin || return 1
    send_message "FZF installed successfully."
}

has_command()
{
    local name
    for name in "$@"; do
        command -v "$name" > /dev/null && return 0
    done
    return 1
}

install_cli_tools()
{
    local fd_package="fd-find" missing=()
    has_command brew && ! has_command apt-get && fd_package="fd"
    has_command zoxide || missing+=(zoxide)
    has_command bat batcat || missing+=(bat)
    has_command fd fdfind || missing+=("$fd_package")
    if [[ ${#missing[@]} -eq 0 ]]; then
        send_message "zoxide, bat and fd are installed already."
        return 0
    fi

    if has_command apt-get; then
        sudo apt-get install -y "${missing[@]}"
    elif has_command brew; then
        brew install "${missing[@]}"
    elif has_command yum; then
        sudo yum install -y "${missing[@]}"
    else
        echo "No supported package manager found (apt-get, brew, yum)." >&2
        return 1
    fi || { echo "Failed to install: ${missing[*]}" >&2; return 1; }
    send_message "Installed: ${missing[*]}"
}

all_ohmyzsh()
{
    install_ohmyzsh
    install_ohmyzsh_conf
}

all_vim()
{
    vim_folder
    install_vim_conf
    install_vim_plug
}

all()
{
    all_ohmyzsh
    all_vim
    install_tmux_conf
    install_fzf
    install_cli_tools
}

isUpdate=$1
if [[ $isUpdate == "true" ]]; then
    cd ~/.dotfiles/
    git pull origin master
    all
    clear
    send_message "Updated successfully!"
    sleep 2
    exit
fi

# Main Menu
clear
selection=
until [ "$selection" = "0" ]; do
    echo "
    PROGRAM MENU
    1 - Install OhMyZsh
    2 - Install OhMyZsh Configs
    3 - Install Vim Plug
    4 - Install Powerline Fonts
    5 - Install All In One
    6 - Install FZF
    7 - Install zoxide, bat, fd
    8 - Install Tmux configs

    0 - exit program
"
    echo -n "Enter selection: "
    read selection
    echo ""
    case $selection in
        1 ) clear; install_ohmyzsh ;;
        2 ) clear; install_ohmyzsh_conf ;;
        3 ) clear; all_vim ;;
        4 ) clear; install_fonts ;;
        5 ) clear; all ;;
        6 ) clear; install_fzf ;;
        7 ) clear; install_cli_tools ;;
        8 ) clear; install_tmux_conf ;;
        0 ) exit ;;
        * ) clear; echo "Please enter 1, 2, 3, 4, 5, 6, 7, 8 or 0"
    esac
done
