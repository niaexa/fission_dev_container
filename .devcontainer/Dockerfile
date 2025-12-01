FROM mcr.microsoft.com/devcontainers/base:bullseye

RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

RUN curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

RUN curl -Lo fission https://github.com/fission/fission/releases/latest/download/fission-linux-amd64 \
    && chmod +x fission \
    && mv fission /usr/local/bin/

RUN helm repo add fission-charts https://fission.github.io/fission-charts/ \
    && helm repo update

