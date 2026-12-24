# Privacy

Arch Colony sends no telemetry, no analytics and no crash reports. It contacts
no server of its own: `[colony]` is served by GitHub.

| When | What is contacted | Why |
|---|---|---|
| Live image, by default | nothing | network interfaces stay down until you answer yes to the question at boot |
| Live image, network on | the NTP pool `[0-3].arch.pool.ntp.org` | systemd-timesyncd sets the clock |
| Live image, network on | the DNS servers your network provides, or else Quad9, Cloudflare and Google | systemd-resolved; those three are systemd's fallback |
| Installer, network on | `https://archlinux.org` | Calamares' internet check. Its GeoIP lookup is turned off |
| Installer, network on | `geo.mirror.pkgbuild.com`, `fastly.mirror.pkgbuild.com`, GitHub | the software you pick, and `[colony]` |
| Installed system | the NTP pool `[0-3].arch.pool.ntp.org` | systemd-timesyncd sets the clock |
| Installed system | the DNS servers your network provides, or else Quad9, Cloudflare and Google | systemd-resolved; those three are systemd's fallback |
| Installed system, if the desktop you picked brings NetworkManager | `ping.archlinux.org` | NetworkManager's connectivity check, an Arch default. The installer enables NetworkManager in place of systemd-networkd when it is present |
| Installed system, weekly | `archlinux.org` | `reflector.timer` reads Arch's mirror status and rewrites `/etc/pacman.d/mirrorlist` |
| Installed system, weekly | `openpgpkey.archlinux.org` and `openpgpkey.master-key.archlinux.org` | `archlinux-keyring-wkd-sync.timer` refreshes the Arch packager keys |
| `pacman -Syu` | the Arch mirrors in `/etc/pacman.d/mirrorlist` | Arch's packages |
| `pacman -Syu` | `github.com` and GitHub's download servers | `[colony]`. GitHub sees the IP address of every download |
| `paru`, when you run it | `aur.archlinux.org` | the AUR |

The Colony programs in `[colony]`, such as
[Colony Firewall Control](https://github.com/Project-Colony/Colony-Firewall-Control#privacy),
have their own privacy policy in their repositories.
