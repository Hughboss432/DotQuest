QS := ./configs/quickshell
TO := $(HOME)/.config/quickshell

quickshell-dependencies:
	sudo pacman -S --needed --noconfirm quickshell

quickshell-config:
	mkdir -p $(TO)
	cp -rf $(QS)/shell.qml $(TO)/

quickshell: \
  quickshell-dependencies \
  quickshell-config

.PHONY: \
  quickshell \
  quickshell-dependencies \
  quickshell-config
