SKWD := $(HOME)/.local/src/skwd
BIN := $(HOME)/.local/bin
SYSTEMD_USER := $(HOME)/.config/systemd/user

SKWD_DEPS := \
	base-devel \
	git \
	rustup \
	clang \
	llvm \
	shaderc \
	vulkan-icd-loader \
	vulkan-headers \
	wayland \
	libxkbcommon \
	fontconfig \
	openssl \
	pkgconf \
	cmake \
	ninja

RUST_VERSION := 1.94.1

# --------------------------------------------------
# Dependencies
# --------------------------------------------------

skwd-wall-dependencies:
	sudo pacman -S --needed --noconfirm $(SKWD_DEPS)
	rustup toolchain install $(RUST_VERSION)

# --------------------------------------------------
# Clone repositories
# --------------------------------------------------

skwd-wall-clone:
	mkdir -p $(SKWD)

	@if [ ! -d "$(SKWD)/skwd-wall/.git" ]; then \
		git clone --branch v2 \
			https://github.com/liixini/skwd-wall.git \
			$(SKWD)/skwd-wall; \
	fi

	@for repo in skwd-deck skwd-paper skwd-lens; do \
		if [ ! -d "$(SKWD)/$$repo/.git" ]; then \
			git clone https://github.com/liixini/$$repo.git \
				$(SKWD)/$$repo; \
		else \
			echo "$$repo already exists, ignoring clone"; \
		fi; \
	done

# --------------------------------------------------
# Build
# --------------------------------------------------

skwd-wall-build: skwd-wall-clone
	cd $(SKWD)/skwd-wall && \
		cargo +$(RUST_VERSION) build --release --locked

	cd $(SKWD)/skwd-deck && \
		cargo +$(RUST_VERSION) build --release --locked -p skwd-walld

	cd $(SKWD)/skwd-deck && \
		cargo +$(RUST_VERSION) build --release --locked -p skwd-wall-scan

	cd $(SKWD)/skwd-paper && \
		cargo +$(RUST_VERSION) build --release --locked -p skwd-wall-vk

# --------------------------------------------------
# Install binaries
# --------------------------------------------------

skwd-wall-install: skwd-wall-build
	mkdir -p $(BIN)

	install -Dm755 \
		$(SKWD)/skwd-wall/target/release/skwd-wall \
		$(BIN)/skwd-wall-v2

	install -Dm755 \
		$(SKWD)/skwd-deck/target/release/skwd-walld \
		$(BIN)/skwd-walld

	install -Dm755 \
		$(SKWD)/skwd-deck/target/release/skwd-wall-scan \
		$(BIN)/skwd-wall-scan

	install -Dm755 \
		$(SKWD)/skwd-paper/target/release/skwd-wall-vk \
		$(BIN)/skwd-wall-vk

# --------------------------------------------------
# Systemd service
# --------------------------------------------------

skwd-wall-service: skwd-wall-install
	mkdir -p $(SYSTEMD_USER)

	printf '%s\n' \
		'[Unit]' \
		'Description=Skwd Deck wallpaper service' \
		'After=basic.target' \
		'Conflicts=skwd-daemon.service' \
		'' \
		'[Service]' \
		'Type=simple' \
		'ExecStart=%h/.local/bin/skwd-walld --wait-for-session' \
		'Restart=on-failure' \
		'RestartSec=2' \
		'Slice=session.slice' \
		'Environment="PATH=%h/.local/bin:/usr/local/bin:/usr/bin"' \
		'' \
		'[Install]' \
		'WantedBy=default.target' \
		> $(SYSTEMD_USER)/skwd-walld.service

	systemctl --user daemon-reload
	systemctl --user enable --now skwd-walld.service

# --------------------------------------------------
# Main target
# --------------------------------------------------

skwd-wall: skwd-wall-dependencies skwd-wall-service

.PHONY: \
	skwd-wall-dependencies \
	skwd-wall-clone \
	skwd-wall-build \
	skwd-wall-install \
	skwd-wall-service \
	skwd-wall

