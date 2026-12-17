#!/bin/bash
if [ "${1}" == "" ]; then
	echo "Syntax: ${0} {beta|usb-beta}"
fi
clonedir="$(pwd)/clones/${1}"
prdir="${clonedir}/pw-core/homeassistant/components/plugwise/"
rm -f index.html "${1}/index.html" "${1}"/diff*html "${1}"/bm_diff*html
# Shallow-fetch all branch tips (no history) for the branch-switch loop in diffy.sh
git -C "${clonedir}/${1}" fetch --depth=1 origin '+refs/heads/*:refs/remotes/origin/*'
cd "${prdir}" || exit
git remote add upstream https://github.com/home-assistant/core.git || :
