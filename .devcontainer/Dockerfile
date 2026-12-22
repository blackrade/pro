FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/root

USER root

RUN apt-get update && apt-get install -y \
    kali-desktop-kde \
    zsh \
    zsh-autosuggestions \
    zsh-syntax-highlighting \
    tigervnc-standalone-server \
    tigervnc-common \
    novnc \
    websockify \
    dbus-x11 \
    supervisor \
    sudo nodejs npm nano kali-linux-headless \
    git curl wget nano tmux \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN chsh -s /usr/bin/zsh root && \
    printf '%s\n' \
    'source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh' \
    'source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' \
    'PROMPT="%n@%m:%~# "' \
    >> /root/.zshrc

WORKDIR /workspace

CMD ["/bin/bash"]
