# fvf-config

System configuration of the Fedora-V Force images, as RPM subpackages. Each one
only adds drop-in files and never edits a file another package owns, so
`dnf remove` brings back Fedora's defaults.

| Subpackage | Files | Effect |
|---|---|---|
| `fvf-branding` | `/etc/issue.d/50-fvf.issue` | FVF welcome text on the console login banner, after Fedora's `/etc/issue` |
| `fvf-system-defaults` | `/usr/lib/systemd/sleep.conf.d/50-fvf-no-sleep.conf` | suspend and hibernation off (many RISC-V boards cannot resume) |
| `fvf-system-defaults-gnome` | `/usr/share/glib-2.0/schemas/50_fvf-no-sleep.gschema.override`, `/etc/gnome-initial-setup/vendor.conf` | no suspend on idle; gnome-initial-setup ignores Fedora's `vendor.conf` |
| `grub2-fedoravforce-theme-enable` | `/etc/grub.d/05_fvf_theme` | loads `grub2-fedoravforce-theme` when `/etc/default/grub` sets no `GRUB_THEME` |

Image-specific settings (root password, kernel command line, build date) stay
in ImageMaker.

## GRUB theme

`/etc/default/grub` belongs to `grub2-tools` and to the administrator, so the
theme is turned on by a `grub.d` script instead. It repeats the `GRUB_THEME`
branch of `00_header`, and does nothing when:

- `GRUB_THEME` is set in `/etc/default/grub` (that theme wins), or
- the output terminal is not `gfxterm` (Fedora uses `gfxterm` when
  `GRUB_TERMINAL_OUTPUT` is empty).

Fedora does not regenerate `grub.cfg` on package changes, so run
`grub2-mkconfig -o /boot/grub2/grub.cfg` after installing or removing the
package. Image builds already do.

## Building

```
make srpm     # build/rpm/SRPMS/
make rpm      # build/rpm/RPMS/noarch/, in the fvf-config-build container
make lint
make test     # installs the RPMs in a Fedora container and checks each effect
```

The container is built from `tools/Dockerfile`
(`docker build -t fvf-config-build tools`).

## License

MIT, see `LICENSES/MIT.txt`.
