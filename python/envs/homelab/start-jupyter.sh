#! /bin/sh
#
# start-jupyter.sh
# Copyright (C) 2024 n3xtchen <echenwen@gmail.com>
#
# Distributed under terms of the GPL-2.0 license.
#

cd ~/Library/LaunchAgents/
ln -s /Users/nextchen/Dev/project_pig/devops-for-homelab/python/envs/homelab/org.n3xtchen.JupyterLab.plist org.n3xtchen.JupyterLab.plist
launchctl load org.n3xtchen.JupyterLab.plist
