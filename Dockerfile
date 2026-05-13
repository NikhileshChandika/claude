FROM mcr.microsoft.com/devcontainers/base:ubuntu-22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openssh-server \
    curl \
    git \
    xz-utils \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN curl https://nodejs.org/dist/v20.19.0/node-v20.19.0-linux-x64.tar.xz \
    -o /tmp/node.tar.xz && \
    tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 && \
    rm /tmp/node.tar.xz

RUN npm install -g @anthropic-ai/claude-code

RUN mkdir /var/run/sshd

RUN useradd -m -s /bin/bash claudecode

RUN echo "claudecode:placeholder" | chpasswd

RUN sed -i 's/password.*pam_pwquality.so.*//' /etc/pam.d/common-password && \
    sed -i 's/password.*pam_unix.so.*/password sufficient pam_unix.so sha512 shadow nullok/' /etc/pam.d/common-password

RUN echo "PermitRootLogin no" > /etc/ssh/sshd_config.d/claudecode.conf && \
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config.d/claudecode.conf && \
    echo "PubkeyAuthentication yes" >> /etc/ssh/sshd_config.d/claudecode.conf && \
    echo "UsePAM yes" >> /etc/ssh/sshd_config.d/claudecode.conf

WORKDIR /workspace
RUN chown claudecode:claudecode /workspace

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]