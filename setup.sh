#!/usr/bin/env bash
set -euo pipefail

echo "=== LiteLLM Local Setup ==="

if ! command -v uv &> /dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> "$HOME/.bashrc"
    source "$HOME/.bashrc"
fi

echo "Creating virtual environment with uv..."
uv venv .venv

echo "Installing LiteLLM Proxy..."
uv pip install --python .venv/bin/python "litellm[proxy]"

if [ ! -f config.yaml ]; then
    cat > config.yaml << 'EOF'
model_list:
  - model_name: test-model
    litellm_params:
      model: openai/gpt-5
      api_key: os.environ/OPENAI_API_KEY

general_settings:
  master_key: sk-admin-12345
  database_url: os.environ/DATABASE_URL
EOF
    echo "Created config.yaml"
fi

if [ ! -f .env ]; then
    cat > .env << 'EOF'
OPENCODE_API_KEY=your-opencode-api-key-here
LITELLM_MASTER_KEY=sk-admin-12345
DATABASE_URL=postgresql://litellm:litellm_password@localhost:5432/litellm
EOF
    echo "Created .env"
fi

echo ""
echo "=== Setup complete ==="
echo "To start LiteLLM:"
echo "  source .venv/bin/activate"
echo "  set -a && source .env && set +a"
echo "  litellm --config config.yaml --port 4000"
echo ""
echo "Dashboard: http://localhost:4000/ui"
echo "Master key: sk-admin-12345"
