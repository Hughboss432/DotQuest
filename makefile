SCH := ./configs

PACMAN_PACKAGES := \
	dolphin \
	librewolf \
	fastfetch \
	flatpak \
	hyprshot \
	swaync \
	noto-fonts \
	noto-fonts-emoji \
	ttf-jetbrains-mono \
	ttf-font-awesome \
	ttf-nerd-fonts-symbols \
	ttf-jetbrains-mono-nerd \
	python-pipx \
	pipewire \
	pipewire-pulse \
	pipewire-alsa \
	pipewire-jack \
	wireplumber \
	pavucontrol

#############
# Essencial Build
#############

dependencies:
	sudo pacman -S --needed --noconfirm hyprland git base-devel
	sudo pacman -S --needed --noconfirm $(PACMAN_PACKAGES)

# yay not used in this project anymore
#        rm -rf /tmp/yay && \
#        git clone https://aur.archlinux.org/yay.git /tmp/yay && \
#                cd /tmp/yay && makepkg -si --needed --noconfirm

#############
# Packages with configs
#############

bashrc:
	$(MAKE) -f $(SCH)/bashrc/makefile bashrc
hypr:
	$(MAKE) -f $(SCH)/hypr/makefile hypr
hyprlock:
	$(MAKE) -f $(SCH)/hyprlock/makefile hyprlock
hypridle:
	$(MAKE) -f $(SCH)/hypridle/makefile hypridle
rofi:
	$(MAKE) -f $(SCH)/rofi/makefile rofi
silentsddm:
	$(MAKE) -f $(SCH)/silentsddm/makefile silentsddm
waybar-cava:
	$(MAKE) -f $(SCH)/waybar-cava/makefile waybar-cava
waypaper:
	$(MAKE) -f $(SCH)/waypaper/makefile waypaper
kitty:
	$(MAKE) -f $(SCH)/kitty/makefile kitty
skwd-wall:
	$(MAKE) -f $(SCH)/skwd-wall/makefile skwd-wall
#quickshell:
#	$(MAKE) -f $(SCH)/quickshell/makefile quickshell

#############
# Installing
#############

install: \
		dependencies \
		bashrc \
		kitty \
		hypr \
		hyprlock \
		hypridle \
		rofi \
		silentsddm \
		skwd-wall \
		waybar-cava
#   quickshell

.PHONY: \
	install \
	dependencies \
	bashrc \
	hypr \
	hyprlock \
	rofi \
	silentsddm \
	kitty \
	skwd-wall \
	waybar-cava
#	quickshell
