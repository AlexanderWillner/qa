# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
FROM node:22-bookworm-slim AS node
FROM eclipse-temurin:25-jdk-noble
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# The base distribution supplies security updates for system packages.
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git python3 python3-venv pipx \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home developer
USER developer
ENV PATH="/home/developer/.local/bin:${PATH}"
RUN pipx install pre-commit==4.6.0 && pipx install rust-just==1.40.0 && pipx install uv==0.13.5
WORKDIR /workspace
