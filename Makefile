.PHONY: unix install packages tools emacs emacs-setup win

# copy the config files into place (overwrites what is there)
unix: emacs
	mkdir -p ~/bin ~/.config/fish
	cp dot-bashrc ~/.bashrc
	cp dot-tmux.conf ~/.tmux.conf
	cp bin/* ~/bin
	cp -r config-fish/. ~/.config/fish/

# everything, for a fresh machine
install:
	$(MAKE) packages
	$(MAKE) tools
	$(MAKE) unix
	$(MAKE) emacs-setup

# system packages (uses sudo)
packages:
	bash apt-packages.sh

# uv, and the python language servers used by emacs-init-python.el
tools: export PATH := $(HOME)/.local/bin:$(PATH)
tools:
	command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh
	uv tool install rassumfrassum
	uv tool install basedpyright
	uv tool install ruff

# only the emacs config
emacs:
	mkdir -p ~/.emacs.d/lisp
	cp dot-emacs ~/.emacs
	cp emacs/*.el ~/.emacs.d/
	cp emacs/lisp/*.el ~/.emacs.d/lisp
	cp -a emacs/lisp/yasnippets ~/.emacs.d/lisp

# download the emacs packages and build the python tree-sitter grammar
emacs-setup: emacs
	emacs --batch -l ~/.emacs --eval "(unless (treesit-ready-p 'python t) (treesit-install-language-grammar 'python))"
	emacs --batch -l ~/.emacs --eval "(unless (treesit-ready-p 'python t) (error \"python grammar is not usable\"))"

win: 
	D='/cygdrive/c/Users/gbfjc/'
	mkdir -p $(D)/.emacs.d/lisp
	mkdir -p $(D)/bin
	cp dot-emacs $(D)/.emacs
	cp emacs/*.el $(D)/.emacs.d/
	cp emacs/lisp/*.el $(D)/.emacs.d/lisp
	cp -a emacs/lisp/yasnippets $(D)/.emacs.d/lisp
	cp dot-Rprofile $(D)/.Rprofile

