#!/bin/sh
# Lets root's dirmngr reach the network, for the weekly refresh of pacman's keys.
#
# archlinux-keyring-wkd-sync.timer is on by default in Arch and runs as root.
# gpg hands the download to dirmngr, which CFC's `system` bundle does not know:
# with no rule and nobody to ask for a root program, it was refused every week,
# and only `sudo cfc blocked` said so.
#
# Root only. dirmngr fetches any address it is asked for, so a rule for every
# user would give each of their programs a way out. The second rule is for name
# lookups: dirmngr asks the servers in /etc/resolv.conf itself.

set -eu

seed() {
	name=$1
	shift
	status=0
	cfc rules show "$name" >/dev/null 2>&1 || status=$?
	# 3 is "no such rule". A rule that is there, edited or disabled ones
	# included, stays as it is.
	if [ "$status" -eq 3 ]; then
		cfc rules add --name "$name" --action allow --exe /usr/bin/dirmngr --uid 0 "$@"
	fi
}

seed default-pacman-keys-https --dst-port 443 --protocol tcp
seed default-pacman-keys-dns --dst-port 53
