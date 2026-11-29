.SILENT:

.PHONY: brew
brew:
	brew bundle install -g

.PHONY: cask
cask:
	brew bundle install --file ~/.homebrew/Brewfile_cask

.PHONY: npm
npm:
	brew bundle install --file ~/.homebrew/Brewfile_npm

.PHONY: go
go:
	brew bundle install --file ~/.homebrew/Brewfile_go

.PHONY: sync
sync:
	./bin/sync_homebrew.sh
