# Setup Claude Code

__Note:__ Needs valid subscription or plan.

```sh
# Configure Cluade Repo
sudo tee /etc/yum.repos.d/claude-code.repo <<'EOF'
[claude-code]
name=Claude Code
baseurl=https://downloads.claude.ai/claude-code/rpm/stable
enabled=1
gpgcheck=1
gpgkey=https://downloads.claude.ai/keys/claude-code.asc
EOF

# Install
sudo dnf install claude-code

# Launch
claude
...
