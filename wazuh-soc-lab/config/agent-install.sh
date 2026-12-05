#!/usr/bin/env bash
# Install and enroll a Wazuh agent (example: the DMZ web server)
sudo WAZUH_MANAGER="192.168.30.10" WAZUH_AGENT_NAME="dmz-web" \
  WAZUH_AGENT_GROUP="Zone-DMZ,Linux" apt-get install -y wazuh-agent
sudo systemctl enable --now wazuh-agent
