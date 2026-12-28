#!/usr/bin/env bash
# Runs the scriptlets of colony-firewall-control and colony-firewall-defaults in
# a temporary directory, with systemctl, nft and usermod replaced by functions
# that write their arguments down. Needs no root and touches nothing else.
#
# What a pass proves: a first installation leaves the file that has the daemon
# filter incoming connections, and only colony-firewall-control writes it. An
# upgrade never writes it, never switches a unit on or off, and does not call off
# a first start that is still waiting. A removal of colony-firewall-defaults
# names the units and the tables of both directions. What systemd, nft and the
# daemon make of it only an installed system shows.

set -euo pipefail

ROOT="$(realpath "$(dirname "$(realpath "$0")")/..")"
TEST=$(mktemp -d -t colony-firewall.XXXXXX)
trap 'rm -rf "$TEST"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

STATE=$TEST/var/lib/colony-firewall
MARKER=$STATE/new-install
PORTS=$STATE/inbound-open.nft
UNIT=$TEST/usr/lib/systemd/system/colony-firewall-nft-inbound.service
PINS=$TEST/sys/fs/bpf/colony-firewall
mkdir -p "$TEST/var/lib" "${UNIT%/*}" "$TEST/etc"
echo 'alice:x:1000:1000::/home/alice:/bin/bash' > "$TEST/etc/passwd"

# The three folders they write to, and the list of users, in the test directory.
for name in control defaults; do
	sed -E "s,(^|[^[:alnum:]_.])/(var/lib/colony-firewall|usr/lib/systemd|sys/fs/bpf|etc/passwd),\1$TEST/\2,g" \
		"$ROOT/packages/colony-firewall-$name/colony-firewall-$name.install" > "$TEST/$name"
done

# run PACKAGE FUNCTION VERSIONS..., the way pacman calls it: sourced by a bash
# without -e, then the function. $said is what it printed, $did the commands.
run() {
	: > "$TEST/did"
	said=$(
		set +eu
		# shellcheck disable=SC2329
		systemctl() { echo "systemctl $*" >> "$TEST/did"; [[ $1 != is-enabled || $enabled == *"$3"* ]]; }
		# shellcheck disable=SC2329
		nft() { echo "nft $*" >> "$TEST/did"; }
		# shellcheck disable=SC2329
		usermod() { echo "usermod $*" >> "$TEST/did"; }
		# shellcheck disable=SC1090
		. "$TEST/$1"
		"${@:2}"
	) || fail "$* failed"
	did=$(<"$TEST/did")
}

says() { [[ $said == *"$1"* ]] || fail "$name: expected '$1' in: $said"; }
silent_about() { [[ $said != *"$1"* ]] || fail "$name: did not expect '$1' in: $said"; }
runs() { [[ $did == *"$1"* ]] || fail "$name: expected '$1' in: $did"; }
there() { [[ -e $1 ]] || fail "$name: $1 is missing"; }
gone() { [[ ! -e $1 ]] || fail "$name: $1 is still there"; }
switches_nothing() {
	! grep -E 'systemctl (enable|disable|preset|start|stop|restart)' <<<"$did" || fail "$name: switches a unit"
}
upgrade() { run control pre_upgrade "$2" "$1"; run control post_upgrade "$2" "$1"; }

OPEN='only SSH and .local'
CLOSED='Incoming connections are not filtered'
RELOAD='systemctl try-reload-or-restart colony-firewall-nft colony-firewall-nft-inbound'
enabled=

name='new installation'
run control post_install 0.12.0-1
[[ $(stat -c '%a %s' "$STATE" "$MARKER") == "750 "*$'\n'"600 0" ]] || fail "$name: wrong mode or content"
says "$OPEN"; silent_about "$CLOSED"
[[ -z $did ]] || fail "$name: colony-firewall-control ran: $did"
before=$(stat -c '%i %y' "$STATE" "$MARKER")
run defaults post_install 20260821-6
[[ $(stat -c '%i %y' "$STATE" "$MARKER") == "$before" ]] || fail "$name: colony-firewall-defaults touched the file too"
silent_about "$OPEN"; silent_about "$CLOSED"
runs 'systemctl preset colony-firewall-nft.service colony-firewalld.service colony-firewall-seed.service'
runs 'usermod -aG colony-firewall alice'
[[ $did != *inbound* ]] || fail "$name: a preset would switch incoming filtering off: $did"
echo "ok    $name"

name='removal before the first start'
run defaults pre_remove 20260821-6
there "$MARKER"
run control pre_remove 0.12.0-1
gone "$STATE"
silent_about 'Your rules'
echo "ok    $name"

name='upgrade during the first start'
run control post_install 0.12.0-1
touch "$STATE/rules.db"
upgrade 0.12.0-1 0.12.1-1
there "$MARKER"
switches_nothing
echo "ok    $name"

name='upgrade from 0.11.1 with an old file'
echo 'ExecStart=/usr/bin/nft' > "$UNIT"
touch "$PORTS"
upgrade 0.11.1-1 0.12.0-1
gone "$MARKER"; gone "$PORTS"
switches_nothing
echo "ok    $name"

name='upgrade from 0.11.1'
upgrade 0.11.1-1 0.12.0-1
gone "$MARKER"
says 'switched nothing on or off'; says "$RELOAD"
silent_about "$OPEN"
switches_nothing
echo "ok    $name"

name='later upgrade, incoming connections filtered'
echo "ExecStartPost=nft -f $PORTS # inbound-open.nft" > "$UNIT"
touch "$PORTS"
enabled='colony-firewall-nft.service colony-firewall-nft-inbound.service'
upgrade 0.12.0-1 0.12.1-1
there "$PORTS"; gone "$MARKER"
silent_about 'switched nothing'; says "$RELOAD"
runs 'systemctl reenable colony-firewall-nft-inbound.service'
switches_nothing
echo "ok    $name"

name='removal of colony-firewall-defaults'
mkdir -p "$PINS/v5"
run defaults pre_remove 20260821-6
unit_line=$(grep 'systemctl disable --now' <<<"$did") || fail "$name: nothing disabled"
for unit in nft-inbound nft seed; do
	[[ $unit_line == *" colony-firewall-$unit.service"* ]] || fail "$name: colony-firewall-$unit stays: $unit_line"
done
[[ $unit_line == *' colony-firewalld.service'* ]] || fail "$name: the daemon stays: $unit_line"
[[ $(tail -n 2 <<<"$did") == $'nft delete table inet colony_firewall\nnft delete table inet colony_firewall_inbound' ]] \
	|| fail "$name: the tables have to go after the units: $did"
gone "$PINS"; there "$STATE/rules.db"
says 'incoming connections included'
echo "ok    $name"

name='removal of colony-firewall-control'
touch "$STATE/inbound-off-reason"
run control pre_remove 0.12.1-1
runs 'colony-firewall-nft-inbound.service'
runs 'nft delete table inet colony_firewall_inbound'
gone "$STATE/inbound-off-reason"; there "$STATE/rules.db"
says 'Your rules and the log of connections stay'
echo "ok    $name"

name='installation where the firewall was before'
run control post_install 0.12.1-1
gone "$MARKER"
says "$CLOSED"; silent_about "$OPEN"
echo "ok    $name"

echo
echo "PASS - only a first installation has incoming connections filtered, an upgrade"
echo "       switches nothing, and a removal takes both directions down."
