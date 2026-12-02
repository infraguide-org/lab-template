#!/usr/bin/env bash
# Source: https://github.com/infraguide-org/lab-template
# Copyright (c) 2026 infraguide.org, MIT License
#
# Lab specific part of the sandbox installation: fetches the lab configs,
# prepares the ssh config and creates the lab environment.
# Run as root after the nfgd.net/setup/sandbox script.
set -euo pipefail
##############################################################################
# vars
NFGD_HOME="/infraguide/setup-sandbox"
REPO="infraguide-org/lab-template"
LAB_NAME="${REPO#*/}"
REF="main"
CONF_DIR="conf"
CONF_DEST="$CONF_DIR"
TESTS_DIR="tests"
TESTS_DEST="$TESTS_DIR"

# the directory should be already created by nfgd.net/setup/sandbox script
cd "$NFGD_HOME"
source /etc/profile.d/60-lab.sh

##############################################################################
# Fetch the configs for the lab
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "https://codeload.github.com/${REPO}/tar.gz/${REF}" \
  | tar -xz -C "$tmp" --strip-components=1

if [ ! -d "${tmp}/${CONF_DIR}" ]
then
  echo "Directory '${CONF_DIR}' not found in ${REPO}@${REF}" >&2
  exit 1
fi

mkdir -p "$CONF_DEST"
cp -a "${tmp}/${CONF_DIR}"/* "$CONF_DEST"/

# remember which lab this sandbox runs, create-vm reads it from here;
# written after the copy, so a file of the lab repo cannot replace it
echo "LAB_NAME=\"$LAB_NAME\"" > "$CONF_DEST/env.sh"

# lab specific tests are optional, they complete the common ones in tests/
# and replace those with the same name
if [ -d "${tmp}/${TESTS_DIR}" ]
then
  mkdir -p "$TESTS_DEST"
  cp -a "${tmp}/${TESTS_DIR}"/* "$TESTS_DEST"/
fi

##############################################################################
# ssh config
# a second run (e.g. after a failed boot) does not add the entries twice
if ! grep -qs "Automatically generated SSH Config" ~/.ssh/config; then
  ./scripts/print-ssh-config  >> ~/.ssh/config
fi

##############################################################################
# create environment

# vars
LAB_INFRA_NODES_GR1="dns|proxy|registry"
LAB_INFRA_NODES_GR2="deployment|recorder"

##############################################################################
# Infra nodes group1
print-create-env-commands  | grep -E "name +($LAB_INFRA_NODES_GR1)" | bash -e

echo ""
echo "Waiting for the first group to get prapared"; sleep 120
echo ""
##############################################################################
# Infra nodes group2
print-create-env-commands  | grep -E "name +($LAB_INFRA_NODES_GR2)" | bash -e

##############################################################################
# More nodes
print-create-env-commands  | grep -v -E "name +($LAB_INFRA_NODES_GR1|$LAB_INFRA_NODES_GR2)" | bash -e
