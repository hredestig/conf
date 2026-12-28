(setq ring-bell-function #'ignore)
(blink-cursor-mode 0)

;; emacs client / server
(require 'server)
(unless (server-running-p)
  (server-start))

(global-font-lock-mode t)
(delete-selection-mode 1)

(setq kill-whole-line t)
(setq comment-column 50)

;; drop the gui
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'menu-bar-mode) (menu-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(setq inhibit-splash-screen t)

(put 'keyboard-escape-quit 'disabled "")
(put 'upcase-region 'disabled nil)
(put 'narrow-to-region 'disabled nil)
