#!/usr/bin/env bash

install() {
    local pkg_mgr
    if command -v dnf >/dev/null 2>&1; then
        pkg_mgr=dnf
    elif command -v apt-get >/dev/null 2>&1; then
        pkg_mgr=apt-get
    else
        echo "error: neither dnf nor apt-get found. unsupported distribution." >&2
        exit 1
    fi

    if ! sudo "$pkg_mgr" install -y zsh; then
        echo "error: failed to install zsh with $pkg_mgr." >&2
        exit 1
    fi

    rsync -av ./home/ ~
    
    echo >> ~/.bashrc
    echo '[[ -f ~/.bashrc.cust ]] && . ~/.bashrc.cust' >> ~/.bashrc

    # zsh
    tar xfz ./dotzsh.tgz
    rm -rf ~/.zsh
    mv ./dotzsh ~/.zsh
    
    # vim
    tar zxvf ./dotvim.tgz
    rm -rf ~/.vim
    mv ./dotvim ~/.vim
    chmod 700 ~/.vim

    # gitstatus dir is required by p10k
    mkdir -p ~/.cache/gitstatus; tar xvf ./gitstatusd-1.5.4-linux-x86_64.tar.gz -C ~/.cache/gitstatus >/dev/null

    # file mode
    chown -R $(id -un): ~/.*.cust ~/.*.conf ~/.gitconfig ~/.p10k.zsh ~/.zshrc
    chmod -R 600 ~/.*.cust ~/.gitconfig ~/.p10k.zsh ~/.zshrc ~/.ssh
    chmod a+X ~/.ssh
    chmod -R 700 ~/.cust ~/.swutil ~/.cache ~/.config
    rm -f ~/.*~

    chsh -s $(which zsh)
}

read -p "This may overwrite existing your current setting files in home directory. Are you sure? (y/n) " -n 1;
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
	install
fi