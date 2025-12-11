#!/bin/bash

sudo apt update
sudo apt install mpv v4l-utils inotify-tools

# link scripts
ln -f vmp.sh /usr/local/bin/vmp.sh
ln -f vmp.service /etc/systemd/system/vmp.service

sudo systemctl daemon-reload
sudo systemctl enable --now vmp.service
