#!/usr/bin/env bash
set -e
set -o noglob

# Setup fisher plugin manager for fish and install plugins
/usr/bin/fish -c "
curl -sL https://git.io/fisher | source && fisher install jorgebucaran/fisher
fisher install decors/fish-colored-man
fisher install edc/bass
fisher install jorgebucaran/autopair.fish
fisher install nickeb96/puffer-fish
fisher install PatrickF1/fzf.fish
"

# Create/update virtual environment
if ! grep -q "venv /workspaces/" .venv/pyvenv.cfg; then
    rm -rf .venv
fi

# Ensure GitHub SSH config is present (use port 443 for restricted networks)
ssh_config="$HOME/.ssh/config"
mkdir -p "$HOME/.ssh"
touch "$ssh_config"
chmod 700 "$HOME/.ssh"
chmod 600 "$ssh_config"

if ! grep -q "^Host github.com$" "$ssh_config"; then
    cat >>"$ssh_config" <<'EOF'
Host github.com
    Hostname ssh.github.com
    Port 443
    User git
EOF
fi