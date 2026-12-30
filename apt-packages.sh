#!/bin/bash
set -e

PACKAGES=( emacs git build-essential ripgrep direnv fish tmux curl )
sudo apt-get update
sudo apt-get install -y "${PACKAGES[@]}"
