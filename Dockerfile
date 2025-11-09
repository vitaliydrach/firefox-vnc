FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV USERNAME=user
ENV HOME=/home/$USERNAME
ENV DISPLAY=:0
ENV XDG_RUNTIME_DIR=/run/user/1000

# Install essential packages and CA certificates
RUN apt-get update && apt-get install -y --no-install-recommends \
    sudo tzdata ca-certificates x11-xserver-utils \
    lxde-core lxde-session lxterminal \
    x11vnc xvfb xterm supervisor dbus-x11 \
    wget tar bzip2 xz-utils \
    && update-ca-certificates \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install multimedia libraries and codecs (Ubuntu 24.04)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    libavcodec-extra \
    gstreamer1.0-libav \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-ugly \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Create a non-root user
RUN useradd -m -s /bin/bash $USERNAME && \
    adduser $USERNAME sudo && \
    echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Setup XDG_RUNTIME_DIR and .Xauthority
RUN mkdir -p $XDG_RUNTIME_DIR && chown -R $USERNAME:$USERNAME $XDG_RUNTIME_DIR
RUN touch $HOME/.Xauthority && chown $USERNAME:$USERNAME $HOME/.Xauthority && chmod 600 $HOME/.Xauthority

# Supervisord logs folder
RUN mkdir -p $HOME/supervisor && chown -R $USERNAME:$USERNAME $HOME/supervisor

# Install official Firefox (tar.xz)
RUN wget -O /tmp/firefox.tar.xz "https://download.mozilla.org/?product=firefox-latest&os=linux64&lang=en-US" && \
    tar -xf /tmp/firefox.tar.xz -C /opt/ && \
    ln -s /opt/firefox/firefox /usr/local/bin/firefox && \
    rm /tmp/firefox.tar.xz

# Copy start script
COPY start-lxde-firefox.sh /usr/local/bin/start-lxde-firefox.sh
RUN chown $USERNAME:$USERNAME /usr/local/bin/start-lxde-firefox.sh
RUN chmod +x /usr/local/bin/start-lxde-firefox.sh

# Copy supervisord config
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

USER $USERNAME

EXPOSE 5900

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
