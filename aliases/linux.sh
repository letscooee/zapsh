#!/usr/bin/env bash

# Linux-specific aliases (loaded only on Linux; see zapsh.sh)
alias o='xdg-open '     # Open a file or directory with its default app: "o xyz.pdf"
alias o.='xdg-open .'   # Open the current directory in the file manager

# Change the system timezone (Debian/Ubuntu)
alias tz='sudo dpkg-reconfigure tzdata'
