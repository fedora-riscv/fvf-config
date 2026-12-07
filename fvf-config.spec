Name:           fvf-config
Version:        1.0
Release:        1%{?dist}
Summary:        System configuration of the Fedora-V Force images

License:        MIT
URL:            https://github.com/fedora-riscv/fvf-config
Source0:        %{url}/archive/v%{version}/%{name}-%{version}.tar.gz

BuildArch:      noarch

%description
Configuration shipped in the Fedora-V Force images. Every subpackage only adds
drop-in files and never edits files owned by other packages, so removing a
subpackage restores Fedora's defaults.


%package -n fvf-branding
Summary:        Fedora-V Force login banner
# owns /etc/issue.d
Requires:       fedora-release-common

%description -n fvf-branding
Adds the Fedora-V Force welcome text to the console login banner through
/etc/issue.d.


%package -n fvf-system-defaults
Summary:        Fedora-V Force system defaults
Requires:       systemd

%description -n fvf-system-defaults
Defaults for Fedora-V Force systems: suspend and hibernation are turned off,
because many RISC-V boards cannot resume yet.


%package -n fvf-system-defaults-gnome
Summary:        Fedora-V Force defaults for GNOME
Requires:       fvf-system-defaults
Requires:       gnome-settings-daemon
Requires:       gnome-initial-setup
Supplements:    (fvf-system-defaults and gnome-shell)

%description -n fvf-system-defaults-gnome
GNOME defaults for Fedora-V Force systems: no suspend on idle, and
gnome-initial-setup does not use Fedora's vendor.conf.


%package -n grub2-fedoravforce-theme-enable
Summary:        Turn on the Fedora-V Force GRUB theme
Requires:       grub2-fedoravforce-theme
# grub-mkconfig_lib; /etc/grub.d is owned by grub2-common
Requires:       grub2-tools

%description -n grub2-fedoravforce-theme-enable
Adds a grub.d script that loads the Fedora-V Force theme when /etc/default/grub
sets no GRUB_THEME. Run grub2-mkconfig after installing or removing it.


%prep
%autosetup


%build
# nothing to build


%install
install -Dpm 0644 branding/50-fvf.issue \
    %{buildroot}%{_sysconfdir}/issue.d/50-fvf.issue
install -Dpm 0644 system-defaults/50-fvf-no-sleep.conf \
    %{buildroot}%{_prefix}/lib/systemd/sleep.conf.d/50-fvf-no-sleep.conf
install -Dpm 0644 gnome/50_fvf-no-sleep.gschema.override \
    %{buildroot}%{_datadir}/glib-2.0/schemas/50_fvf-no-sleep.gschema.override
install -Dpm 0644 gnome/vendor.conf \
    %{buildroot}%{_sysconfdir}/gnome-initial-setup/vendor.conf
install -Dpm 0755 grub/05_fvf_theme \
    %{buildroot}%{_sysconfdir}/grub.d/05_fvf_theme


%check
sh -n grub/05_fvf_theme


%files -n fvf-branding
%license LICENSES/MIT.txt
%doc README.md
%config(noreplace) %{_sysconfdir}/issue.d/50-fvf.issue

%files -n fvf-system-defaults
%license LICENSES/MIT.txt
%doc README.md
%dir %{_prefix}/lib/systemd/sleep.conf.d
%{_prefix}/lib/systemd/sleep.conf.d/50-fvf-no-sleep.conf

%files -n fvf-system-defaults-gnome
%license LICENSES/MIT.txt
%doc README.md
%{_datadir}/glib-2.0/schemas/50_fvf-no-sleep.gschema.override
%dir %{_sysconfdir}/gnome-initial-setup
%config(noreplace) %{_sysconfdir}/gnome-initial-setup/vendor.conf

%files -n grub2-fedoravforce-theme-enable
%license LICENSES/MIT.txt
%doc README.md
# code, not configuration: customise with 40_custom instead
%{_sysconfdir}/grub.d/05_fvf_theme


%changelog
* Mon Dec 07 2026 Guoguo <i@qwq.trade> - 1.0-1
- Initial package
