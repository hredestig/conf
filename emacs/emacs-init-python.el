;;; emacs-init-python.el --- Python IDE -*- lexical-binding: t; -*-

;; The external tools (language servers, ripgrep, a C compiler) and the
;; tree-sitter grammar are installed by `make install' in the conf repo.
;;
;; Per project:
;;   uv add --dev pytest debugpy ipython
;;   echo 'export VIRTUAL_ENV=$PWD/.venv; PATH_add .venv/bin' > .envrc
;;   direnv allow

;; `uv tool' installs here; a desktop-launched Emacs may not have it on PATH.
(let ((bin (expand-file-name "~/.local/bin")))
  (when (file-directory-p bin)
    (add-to-list 'exec-path bin)
    (unless (member bin (split-string (or (getenv "PATH") "") ":"))
      (setenv "PATH" (concat bin ":" (getenv "PATH"))))))

;;;; Minibuffer and completion

(when (require 'vertico nil t) (vertico-mode 1))
(when (require 'marginalia nil t) (marginalia-mode 1))
(when (require 'orderless nil t)
  (setq completion-styles '(orderless basic)
        completion-category-overrides '((file (styles basic partial-completion)))))
(savehist-mode 1)
(recentf-mode 1)
(which-key-mode 1)

(when (require 'consult nil t)
  ;; a remap, so it covers both C-x b and C-x C-b
  (global-set-key [remap switch-to-buffer] #'consult-buffer)
  (global-set-key [remap goto-line] #'consult-goto-line)
  (global-set-key (kbd "M-s r") #'consult-ripgrep)
  (global-set-key (kbd "M-s l") #'consult-line)
  (global-set-key (kbd "M-s i") #'consult-imenu)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(when (require 'corfu nil t)
  (setq corfu-auto t
        corfu-auto-delay 0.15
        corfu-auto-prefix 2)
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1))

;;;; Git gutter

(when (require 'diff-hl nil t)
  (global-diff-hl-mode 1)
  (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))

;;;; Tree-sitter

;; Pinned: newer grammars can break the font-lock queries in Emacs 30.
(setq treesit-language-source-alist
      '((python "https://github.com/tree-sitter/tree-sitter-python" "v0.23.6")))
(when (and (require 'treesit nil t) (treesit-ready-p 'python t))
  (add-to-list 'major-mode-remap-alist '(python-mode . python-ts-mode)))

;;;; Language server

(defvar my/python-lsp "basedruff"
  "rass preset: \"basedruff\" (basedpyright + ruff) or \"tyruff\" (ty + ruff).")

(setq eglot-autoshutdown t
      eglot-extend-to-xref t)
(setq-default eglot-workspace-configuration
              '(:basedpyright
                (:disableOrganizeImports t   ; ruff does this
                 :analysis (:typeCheckingMode "standard"
                            :diagnosticMode "openFilesOnly"))))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               `((python-mode python-ts-mode)
                 . ,(lambda (&rest _) (list "rass" my/python-lsp))))
  (define-key eglot-mode-map (kbd "S-<f6>") #'eglot-rename)
  (define-key eglot-mode-map (kbd "M-RET") #'eglot-code-actions)
  (define-key eglot-mode-map (kbd "M-<f7>") #'xref-find-references))

(with-eval-after-load 'flymake
  (define-key flymake-mode-map (kbd "<f2>") #'flymake-goto-next-error)
  (define-key flymake-mode-map (kbd "S-<f2>") #'flymake-goto-prev-error))

(defun my/python-format-on-save ()
  "Format with ruff, but never let a server problem block saving."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (with-demoted-errors "Format failed: %S"
      (eglot-format-buffer))))

;;;; REPL

(setq python-indent-guess-indent-offset-verbose nil
      python-shell-dedicated 'project)

(defun my/python-pick-interpreter (&rest _)
  "Use ipython when the current environment has it."
  (if (executable-find "ipython")
      (setq-local python-shell-interpreter "ipython"
                  python-shell-interpreter-args "-i --simple-prompt")
    (setq-local python-shell-interpreter "python3"
                python-shell-interpreter-args "-i")))
;; Decided when a REPL starts: mode hooks run before direnv has been applied.
(advice-add 'python-shell-calculate-command :before #'my/python-pick-interpreter)

;;;; Tests and debugger

(defun my/python-test-id ()
  "Return the pytest node id for the test at point, or just the file."
  (let ((file (file-relative-name buffer-file-name (my/python-root)))
        (defun-name (python-info-current-defun)))
    (if defun-name
        (concat file "::" (string-replace "." "::" defun-name))
      file)))

(defun my/python-root ()
  (if-let* ((project (project-current)))
      (expand-file-name (project-root project))
    default-directory))

(defun my/python-debug-test ()
  "Debug the pytest test at point."
  (interactive)
  (require 'dape)
  (dape (dape--config-eval 'debugpy-module
                           (list :module "pytest"
                                 :args (vector "-s" (my/python-test-id))
                                 'command-cwd (my/python-root)
                                 :cwd (my/python-root)))))

(global-set-key (kbd "C-<f8>") #'dape-breakpoint-toggle)
(with-eval-after-load 'dape
  (setq dape-buffer-window-arrangement 'right)
  (global-set-key (kbd "<f8>") #'dape-next)
  (global-set-key (kbd "S-<f7>") #'dape-step-in) ; plain f7 is replace-string
  (global-set-key (kbd "S-<f8>") #'dape-step-out)
  (global-set-key (kbd "<f9>") #'dape-continue))

(defvar-keymap my/python-map
  :doc "Python commands, on C-c p."
  "t" #'python-pytest-run-def-or-class-at-point
  "f" #'python-pytest-file
  "a" #'python-pytest
  "l" #'python-pytest-last-failed
  "p" #'python-pytest-dispatch
  "d" #'my/python-debug-test
  "D" #'dape
  "b" #'dape-breakpoint-toggle
  "r" #'eglot-rename
  "o" #'eglot-code-action-organize-imports
  "e" #'flymake-show-project-diagnostics
  "s" #'run-python)

;;;; Hook it all up

(load "python-extras" nil t)

(defun my/python-setup ()
  (local-set-key (kbd "C-c p") my/python-map)
  (local-set-key (kbd "C-c C-e") #'python-extras-run-line)
  (local-set-key (kbd "C-c C-g") #'python-extras-run-line-no-indent)
  (when (executable-find "rass") (eglot-ensure))
  (add-hook 'before-save-hook #'my/python-format-on-save nil t))
;; python-base-mode covers both python-mode and python-ts-mode
(add-hook 'python-base-mode-hook #'my/python-setup)

;; Buffer-local direnv environments.  envrc wants to be enabled last.
(when (and (executable-find "direnv") (require 'envrc nil t))
  (envrc-global-mode 1))
