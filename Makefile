# SPDX-License-Identifier: MIT
# Install everything with "make install", or one part with install-rotation, install-osk,
# install-idle-lock, install-charge-limit, install-config. DESTDIR and PREFIX work as usual.
PREFIX ?= /usr
BINDIR ?= $(PREFIX)/bin
SBINDIR ?= $(PREFIX)/sbin
DATADIR ?= $(PREFIX)/share
UDEVDIR ?= $(PREFIX)/lib/udev/rules.d
UNITDIR ?= $(PREFIX)/lib/systemd/system
SYSCONFDIR ?= /etc
AUTOSTART = $(DESTDIR)$(SYSCONFDIR)/xdg/autostart
APPS = $(DESTDIR)$(DATADIR)/applications

all:
	@echo "Nothing to build. Run: make install (or install-<part>)"

install: install-rotation install-osk install-idle-lock install-charge-limit install-config

install-rotation:
	install -Dm755 rotation/srt-rotate $(DESTDIR)$(BINDIR)/srt-rotate
	install -Dm755 rotation/srt-autorotate $(DESTDIR)$(BINDIR)/srt-autorotate
	install -Dm644 rotation/srt-rotate.desktop $(APPS)/srt-rotate.desktop
	install -Dm644 rotation/srt-rotate-autostart.desktop $(AUTOSTART)/srt-rotate.desktop

install-osk:
	install -Dm755 osk/srt-osk $(DESTDIR)$(BINDIR)/srt-osk
	install -Dm755 osk/srt-osk-cover $(DESTDIR)$(BINDIR)/srt-osk-cover
	install -Dm644 osk/srt-osk.desktop $(APPS)/srt-osk.desktop
	install -Dm644 osk/srt-osk-cover-autostart.desktop $(AUTOSTART)/srt-osk-cover.desktop

install-idle-lock:
	install -Dm755 idle-lock/srt-idle-lock $(DESTDIR)$(BINDIR)/srt-idle-lock
	install -Dm755 idle-lock/srt-idle-lock-start $(DESTDIR)$(BINDIR)/srt-idle-lock-start
	install -Dm644 idle-lock/srt-idle-lock-autostart.desktop $(AUTOSTART)/srt-idle-lock.desktop
	install -Dm644 idle-lock/srt-idle-lock.conf.example $(DESTDIR)$(DATADIR)/doc/surface-rt-tools/srt-idle-lock.conf.example

install-charge-limit:
	install -Dm755 charge-limit/charge-limit $(DESTDIR)$(SBINDIR)/charge-limit
	install -Dm644 charge-limit/charge-limit.conf $(DESTDIR)$(SYSCONFDIR)/charge-limit.conf
	install -Dm644 charge-limit/charge-limit.service $(DESTDIR)$(UNITDIR)/charge-limit.service
	install -Dm755 charge-limit/charge-limit-genmon $(DESTDIR)$(BINDIR)/charge-limit-genmon
	install -Dm755 charge-limit/charge-limit-settings $(DESTDIR)$(BINDIR)/charge-limit-settings
	install -Dm644 charge-limit/charge-limit-settings.desktop $(APPS)/charge-limit-settings.desktop
	install -Dm644 charge-limit/org.open-surface-rt.charge-limit.policy \
		$(DESTDIR)$(DATADIR)/polkit-1/actions/org.open-surface-rt.charge-limit.policy

# Surface-specific settings for keyclick (Wayland access to the cover keyboard) and
# gtklock-osk-module (keyboard shown while the cover is detached).
install-config:
	install -Dm644 config/70-keyclick-surface-cover.rules $(DESTDIR)$(UDEVDIR)/70-keyclick-surface-cover.rules
	install -Dm644 config/gtklock/config.ini $(DESTDIR)$(SYSCONFDIR)/xdg/gtklock/config.ini

.PHONY: all install install-rotation install-osk install-idle-lock install-charge-limit install-config
