# Use an official Python runtime as a parent image
FROM python:3.10-slim-bookworm

# Set the working directory in the container
WORKDIR /app

# Install uv
RUN apt-get update && apt-get install -y curl && \
    curl -LsSf https://astral.sh/uv/install.sh | sh && \
    echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> "$HOME/.bashrc" && \
    ln -s /root/.cargo/bin/uv /usr/local/bin/uv && \
    ls -l /root/.cargo/bin/ && \
    ls -l /usr/local/bin/ && \
    echo $PATH

# Create a virtual environment
RUN /root/.cargo/bin/uv venv .venv

# Install litellm[proxy]
RUN .venv/bin/uv pip install litellm[proxy]

# Copy the configuration files
COPY config.yaml .
# COPY .env . # Railway injects environment variables, so .env is not needed in the Docker image.

# Expose the port litellm runs on
EXPOSE 4000

# Set the command to run the LiteLLM proxy
CMD ["/bin/bash", "-c", "source .venv/bin/activate && litellm --config config.yaml --port 4000"]
