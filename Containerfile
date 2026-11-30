FROM docker.io/library/node:24-trixie-slim

ARG NVIM_VERSION=v0.12.6

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git openssh-client unzip gzip xz-utils \
      gcc libc6-dev make python3 python3-venv ripgrep fd-find lazygit ncurses-term less procps \
 && ln -s /usr/bin/fdfind /usr/local/bin/fd \
 && ln -s /usr/bin/python3 /usr/local/bin/python \
 && rm -rf /var/lib/apt/lists/* \
 && case "$(uname -m)" in x86_64) a=x86_64 ;; aarch64) a=arm64 ;; *) exit 1 ;; esac \
 && curl -fsSL "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-${a}.tar.gz" \
    | tar xz --no-same-owner -C /usr/local --strip-components=1

# Everything that should persist lives in /nvi; the launcher bind-mounts the
# playground directory there.
ENV LANG=C.UTF-8 SHELL=/bin/bash HOME=/nvi \
    XDG_CONFIG_HOME=/nvi/config XDG_DATA_HOME=/nvi/data \
    XDG_STATE_HOME=/nvi/state XDG_CACHE_HOME=/nvi/cache

# Repos may belong to another user on shared machines.
RUN git config --system --add safe.directory '*' \
 && git clone --depth 1 https://github.com/LazyVim/starter /nvi/config/nvim \
 && rm -rf /nvi/config/nvim/.git /nvi/config/nvim/lua/plugins/example.lua \
 # servers may be offline: no background update checks
 && perl -0pi -e 's/(checker\s*=\s*\{\s*enabled\s*=\s*)true/${1}false/' /nvi/config/nvim/lua/config/lazy.lua

# ansible-lint's own venv (installed by Mason) also holds ansible itself.
ENV PATH=$PATH:/nvi/data/nvim/mason/packages/ansible-lint/venv/bin \
    ANSIBLE_HOME=/nvi/cache/ansible

COPY config/ /nvi/config/nvim/
COPY bake.lua /tmp/bake.lua

# Bake plugins, parsers and language servers so nothing is downloaded at runtime.
RUN nvim --headless "+Lazy! sync" +qa \
 && nvim --headless "+luafile /tmp/bake.lua" \
 # common collections, so offline linting can resolve their modules
 && ansible-galaxy collection install -p /usr/share/ansible/collections ansible.posix community.general \
 && rm -rf /nvi/cache /nvi/.npm /nvi/.cache \
 # keep the copy outside /nvi, where the bind mount can't hide it
 && mkdir /opt/nvi && mv /nvi/config /nvi/data /opt/nvi/

WORKDIR /work
COPY entrypoint.sh /usr/local/bin/nvi-entrypoint
ENTRYPOINT ["/usr/local/bin/nvi-entrypoint"]
CMD ["nvim"]
