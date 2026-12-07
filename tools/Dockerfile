FROM registry.fedoraproject.org/fedora:45
RUN dnf -y install --setopt=install_weak_deps=False \
        rpm-build rpmlint git-core \
        grub2-tools grub2-common e2fsprogs util-linux util-linux-script \
        systemd glib2 cpio \
    && dnf clean all
# only the schemas the -gnome subpackage overrides, not the GNOME stack
RUN cd /tmp && dnf -y download gnome-settings-daemon \
    && rpm2cpio gnome-settings-daemon-*.rpm | cpio -id --quiet \
         './usr/share/glib-2.0/schemas/org.gnome.settings-daemon.plugins.power.gschema.xml' \
         './usr/share/glib-2.0/schemas/org.gnome.settings-daemon.enums.xml' \
    && cp usr/share/glib-2.0/schemas/* /usr/share/glib-2.0/schemas/ \
    && glib-compile-schemas /usr/share/glib-2.0/schemas \
    && rm -rf /tmp/* && dnf clean all
