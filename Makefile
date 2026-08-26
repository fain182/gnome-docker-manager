UUID = docker-manager@omerfarukgungor
EXT_DIR = $(HOME)/.local/share/gnome-shell/extensions/$(UUID)

.PHONY: test schemas install uninstall

test:
	node --test tests/

schemas:
	glib-compile-schemas schemas/

install: schemas
	@if [ -e "$(EXT_DIR)" ] && [ ! -L "$(EXT_DIR)" ]; then \
		echo "$(EXT_DIR) exists and is not a symlink, refusing to replace it"; \
		exit 1; \
	fi
	ln -sfn "$(CURDIR)" "$(EXT_DIR)"
	@echo "Linked $(EXT_DIR) -> $(CURDIR). Log out and back in to load the code."

uninstall:
	@if [ -L "$(EXT_DIR)" ]; then \
		rm "$(EXT_DIR)"; \
		echo "Removed $(EXT_DIR)"; \
	else \
		echo "$(EXT_DIR) is not a symlink, leaving it alone"; \
	fi
