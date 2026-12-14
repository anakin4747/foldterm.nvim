FROM archlinux

RUN pacman -Syu --noconfirm \
    cloc \
    cmake \
    cocogitto \
    curl \
    gcc \
    git \
    jq \
    make \
    sudo \
    which \
    zig

COPY plenary-patches /plenary-patches

RUN mkdir -p /usr/local/share/nvim/site/pack/plenary/start && \
    cd /usr/local/share/nvim/site/pack/plenary/start && \
    git clone --depth 1 https://github.com/nvim-lua/plenary.nvim.git && \
    git -C plenary.nvim apply /plenary-patches/*.patch

COPY neovim-patches /neovim-patches

RUN git clone --depth 1 https://github.com/neovim/neovim.git /opt/neovim && \
    git -C /opt/neovim apply /neovim-patches/*.patch && \
    make -C /opt/neovim CMAKE_BUILD_TYPE=Release && \
    make -C /opt/neovim install
