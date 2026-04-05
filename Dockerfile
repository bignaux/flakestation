# syntax=docker/dockerfile:1

# see https://github.com/redoracle/nixos/blob/master/Dockerfile

# instead of "ps2dev/ps2dev:latest" you can use different tags, for example for old projects you can use "ps2dev/ps2dev:v1.0"
# ps2dev -> ps2sdk-ports -> gskit -> ps2sdk -> ps2toolchain -> ps2toolchain-*
FROM ghcr.io/ps2dev/ps2dev:latest

# Add non-root user 'nixuser'
RUN addgroup -g 1000 nixuser && \
    adduser -D -u 1000 -G nixuser -s /bin/bash nixuser && \
    echo "nixuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    mkdir -m 0755 /nix && chown nixuser:nixuser /nix

# Install nix dependencies
RUN apk update && apk add --no-cache \
    bash coreutils curl tar sed xz gnupg sudo shadow \
    build-base git

USER nixuser
WORKDIR /home/nixuser
ENV HOME=/home/nixuser USER=nixuser
ENV NIXPKGS_ALLOW_UNFREE=1

# Run single-user installation
RUN curl -L https://nixos.org/nix/install | bash -s -- --no-daemon
    
# Initialize Nix environment
RUN . /home/nixuser/.nix-profile/etc/profile.d/nix.sh && \
    nix-channel --update

#ENV PATH="/nix/var/nix/profiles/default/bin:${PATH}"
#ENV NIX_PATH=nixpkgs=/home/nixuser/.nix-defexpr/channels/nixpkgs
ENV PATH="/home/nixuser/.nix-profile/bin:/home/nixuser/.nix-profile/sbin:${PATH}"
#ENV BASH_ENV=/home/nixuser/.nix-profile/etc/profile.d/nix.sh

RUN mkdir -p ~/.config/nix && \
    echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf

COPY flake.nix flake.lock* ./

#RUN nix develop --command true
RUN nix profile add .

ENV PATH="/home/nixuser/.local/state/nix/profiles/profile/bin:${PATH}"

CMD ["bash"]
