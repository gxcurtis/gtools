# Setting Up AI Agents

## Setup Claude Code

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

## Setup Codex (OpenAI)

__Note:__ Needs valid subscription or plan.

...sh
curl -fsSL https://chatgpt.com/codex/install.sh | sh
...

## Ollama

...sh
curl -fsSL https://ollama.com/install.sh | sh

sudo systemctl enable --now ollama
systemctl status ollama

ollama pull qwen3:8b
ollama run qwen3:8b

# Use with Codex
codex --oss --local-provider ollama -m qwen3:8b
# or...
ollama launch codex
...

