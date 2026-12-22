#!/usr/bin/env bash
# Source: https://github.com/infraguide-org/lab-template
# Copyright (c) 2026 infraguide.org, MIT License
#
# create-env of setup-sandbox (the default), with the settings of this lab:
# fetches the configs of the lab and of its dependencies (conf/meta.yaml)
# and builds their hosts. The lab to build comes from conf/env.sh of the
# sandbox (LAB_NAME). Run as root after the nfgd.net/setup/sandbox script.
set -euo pipefail

NFGD_HOME="/infraguide/setup-sandbox"

source "$NFGD_HOME/scripts/create-env"

##############################################################################
# the tmux session of the lab on deployment, once it is up, merged with the
# windows of its dependencies, for the alias lab-stack (scripts/infra/
# deployment.sh of setup-sandbox)
wait_for_ssh deployment
./scripts/get-config conf/tmuxp | ssh deployment "cat > tmuxp.yaml"
