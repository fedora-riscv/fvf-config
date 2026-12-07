#!/bin/bash
# Install the built RPMs in a throwaway Fedora container and check each effect.
# Run through `make test` (needs --privileged for the loop-mounted /boot).
set -euo pipefail

RPMS=/p/build/rpm/RPMS/noarch
FVF_TOOL=${FVF_TOOL:-http://openkoji.iscas.ac.cn/kojifiles/repos/fvf-tool/latest/riscv64/}
fail=0
ok()  { echo "PASS: $*"; }
bad() { echo "FAIL: $*"; fail=1; }

# grub2-probe needs /boot on a real block device
truncate -s 64M /tmp/boot.img
mkfs.ext4 -q /tmp/boot.img
mount -o loop /tmp/boot.img /boot

dnf -y -q install --repofrompath=fvf-tool,"$FVF_TOOL" \
    --setopt=fvf-tool.gpgcheck=0 grub2-fedoravforce-theme >/dev/null

# the -gnome subpackage requires the full GNOME stack; its effects are checked
# against the schema extracted into the image instead
rpm -i --nodeps --nosignature "$RPMS"/*.rpm
rpm -V --nodeps fvf-branding fvf-system-defaults fvf-system-defaults-gnome \
    grub2-fedoravforce-theme-enable && ok "rpm -V clean" || bad "rpm -V"

# branding
# agetty needs a terminal
issue=$(script -qc "agetty --show-issue" /dev/null 2>/dev/null || true)
grep -q 'Fedora-V Force disk image' <<<"$issue" && ok "issue.d text shown" || bad "issue.d text"
grep -q 'Kernel' <<<"$issue" && ok "Fedora /etc/issue kept" || bad "Fedora /etc/issue lost"

# sleep
systemd-analyze cat-config systemd/sleep.conf | grep -q '^AllowSuspend=no' \
    && ok "sleep.conf.d drop-in read" || bad "sleep.conf.d drop-in"

# GNOME
v=$(GSETTINGS_BACKEND=memory gsettings get org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type)
[ "$v" = "'nothing'" ] && ok "gschema override ($v)" || bad "gschema override ($v)"

# GRUB: same output as 00_header with GRUB_THEME set
export pkgdatadir=/usr/share/grub GRUB_TERMINAL_OUTPUT=gfxterm
out=$(/etc/grub.d/05_fvf_theme 2>/dev/null)
echo "$out" | sed 's/^/  | /'
grep -q '^set theme=.*/themes/fedoravforce/theme.txt$' <<<"$out" && ok "grub theme set" || bad "grub theme"
[ "$(grep -c '^loadfont ' <<<"$out")" -eq 2 ] && ok "grub loads 2 theme fonts" || bad "grub fonts"
ref=$(GRUB_THEME=/boot/grub2/themes/fedoravforce/theme.txt /etc/grub.d/00_header 2>/dev/null \
      | sed -n '/^insmod gfxmenu/,/^export theme/p')
[ -n "$ref" ] && [ "$(sed -n '/^insmod gfxmenu/,/^export theme/p' <<<"$out")" = "$ref" ] \
    && ok "matches 00_header theme block" || bad "differs from 00_header theme block"
[ -z "$(GRUB_THEME=/other/theme.txt /etc/grub.d/05_fvf_theme 2>/dev/null)" ] \
    && ok "admin GRUB_THEME wins" || bad "admin GRUB_THEME"
[ -z "$(GRUB_TERMINAL_OUTPUT=console /etc/grub.d/05_fvf_theme 2>/dev/null)" ] \
    && ok "console terminal skipped" || bad "console terminal"

# removal
rpm -e fvf-branding fvf-system-defaults-gnome fvf-system-defaults grub2-fedoravforce-theme-enable
for f in /etc/issue.d/50-fvf.issue /usr/lib/systemd/sleep.conf.d/50-fvf-no-sleep.conf \
         /usr/share/glib-2.0/schemas/50_fvf-no-sleep.gschema.override \
         /etc/gnome-initial-setup/vendor.conf /etc/grub.d/05_fvf_theme; do
    [ ! -e "$f" ] || bad "left behind: $f"
done
v=$(GSETTINGS_BACKEND=memory gsettings get org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type)
[ "$v" != "'nothing'" ] && ok "removal restores GNOME default ($v)" || bad "gschema still overridden"
systemd-analyze cat-config systemd/sleep.conf | grep -q '^AllowSuspend=no' \
    && bad "sleep still off after removal" || ok "removal restores sleep"

umount /boot
exit $fail
