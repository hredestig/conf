;; magit
(global-set-key (kbd "C-c j") #'magit-status)

;; iedit
(global-set-key (kbd "C-c t") #'iedit-mode)

;; outlook (windows only)
(when (eq system-type 'windows-nt)
  (require 'outlookedit))

;; groovy-mode, markdown-mode, graphviz-dot-mode: loaded via package autoloads
(add-to-list 'auto-mode-alist '("\\.Rmd\\'" . markdown-mode))
(add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-mode))

;; sh
(defun sh-send-line-or-region (&optional step)
  (interactive)
  (let ((proc (get-process "shell"))
        pbuff min max command)
    (unless proc
      (let ((currbuff (current-buffer)))
        (shell)
        (switch-to-buffer currbuff)
        (setq proc (get-process "shell"))))
    (setq pbuff (process-buffer proc))
    (if (use-region-p)
        (setq min (region-beginning)
              max (region-end))
      (setq min (line-beginning-position)
            max (line-end-position)))
    (setq command (concat (buffer-substring min max) "\n"))
    (with-current-buffer pbuff
      (goto-char (process-mark proc))
      (insert command)
      (move-marker (process-mark proc) (point)))
    (process-send-string proc command)
    (display-buffer (process-buffer proc) t)
    (when step
      (goto-char max)
      (forward-line 1))))

(defun sh-send-line-or-region-and-step ()
  (interactive)
  (sh-send-line-or-region t))
(defun sh-switch-to-process-buffer ()
  (interactive)
  (pop-to-buffer (process-buffer (get-process "shell")) t))

;; yas
(with-eval-after-load 'yasnippet
  (add-to-list 'yas-snippet-dirs (concat prefix "yasnippets")))
(when (require 'yasnippet nil t)
  (yas-global-mode 1)
  (global-set-key (kbd "C-c g") #'yas-expand))

;; cua (rectangles only)
(setq cua-enable-cua-keys nil)
(setq cua-toggle-set-mark nil)
(cua-mode 1)
(global-set-key (kbd "C-c i") #'cua-set-rectangle-mark)

;; auctex
(setq TeX-auto-save t)
(setq TeX-parse-self t)
(setq reftex-plug-into-AUCTeX t)

;; make eshell use a visual terminal for these commands
(with-eval-after-load 'em-term
  (dolist (cmd '("vim" "zsh" "perldoc" "mc" "bash" "lynx"))
    (add-to-list 'eshell-visual-commands cmd)))

;; python
(load "python-extras" nil t)
(add-hook 'python-mode-hook
          (lambda ()
            (local-set-key (kbd "C-c C-e") #'python-extras-run-line)
            (local-set-key (kbd "C-c C-g") #'python-extras-run-line-no-indent)))

;; ess
(setq inferior-R-args "--no-restore-history --no-save --no-restore ")
(setq ess-eval-visibly nil)
(setq ess-use-tracebug t)
(setq ess-roxy-str "#'")
(setq comint-scroll-to-bottom-on-input t)
(setq comint-scroll-to-bottom-on-output t)
(setq comint-move-point-for-output t)
(setq comint-scroll-show-maximum-output t)
(with-eval-after-load 'ess-r-mode
  ;; old smart-assign behaviour: "<" inserts " <- ", pressing it again gives "<"
  (define-key ess-r-mode-map (kbd "<") #'ess-insert-assign)
  (define-key inferior-ess-r-mode-map (kbd "<") #'ess-insert-assign)
  ;; "_" is just an underscore
  (define-key ess-r-mode-map (kbd "_") #'self-insert-command)
  (define-key inferior-ess-r-mode-map (kbd "_") #'self-insert-command))
(add-hook 'ess-mode-hook (lambda ()
                           (subword-mode t)
                           (auto-fill-mode t)
                           (setq fill-column 80)))

;; org-mode
(setq org-todo-keywords
      '((sequence "TODO(t)" "STARTED(s!)" "WAIT(w@/!)" "|" "DONE(d!)"
                  "CANCELED(c@)" "DELEGATED(e@)")))
(setq org-html-xml-declaration "<!-- <xml version=\"1.0\" encoding=\"utf-8\"> -->")
(setq org-export-with-latex t)
(setq org-hide-block-startup t)
(setq org-hide-leading-stars nil)
(global-set-key (kbd "C-c l") #'org-store-link)
(global-set-key (kbd "C-c a") #'org-agenda)
(setq org-log-done t)
(setq org-directory "~/notes")
(setq org-default-notes-file (concat org-directory "/notes.org"))

(defun my/org-babel-result-file-collision-p ()
  "Return the :file of the src block at point if another block uses it too."
  (let* ((info (org-babel-get-src-block-info))
         (result-file (cdr (assoc :file (nth 2 info)))))
    (when (and result-file
               (save-excursion
                 (goto-char (point-min))
                 (let ((re (concat ":file +" (regexp-quote result-file))))
                   (and (re-search-forward re nil t)
                        (re-search-forward re nil t)))))
      result-file)))

(defun my/org-babel-stop-on-collision (orig &rest args)
  "Stop execution of a result file defined more than once."
  (let ((f (my/org-babel-result-file-collision-p)))
    (if f
        (error "%s defined in more than one source block" f)
      (apply orig args))))

(with-eval-after-load 'org
  (load "2org" nil t)
  (advice-add 'org-babel-execute-maybe :around #'my/org-babel-stop-on-collision))

(add-hook 'org-mode-hook
          (lambda ()
            (visual-line-mode t)
            (abbrev-mode)
            (setq-local ess-dialect "R")
            (font-lock-add-keywords nil
                                    '(("\\\\cite.\\{0,1\\}{[^}]*}" . font-lock-keyword-face)
                                      ("\\\\ref.\\{0,1\\}{[^}]*}" . font-lock-keyword-face)))
            (local-set-key (kbd "C-c (") #'2org-insert-inline-math)
            (local-set-key (kbd "C-c E") #'2org-insert-equation)
            (local-set-key (kbd "C-c c") #'org-babel-new-hash-no-eval)
            (local-set-key (kbd "C-c C-z") #'ess-switch-to-end-of-ESS)
            (local-set-key (kbd "C-c C-g") #'org-set-tags-command)))

;; markerpen
(require 'markerpen)
(global-set-key (kbd "C-c m") #'markerpen-mark-region)
(global-set-key (kbd "C-c M") #'markerpen-clear-all-marks)

;; tabs / workspaces (built-in replacement for elscreen; prefix C-x t)
(setq tab-bar-show nil)
(tab-bar-mode 1)

;; dired
(setq dired-recursive-deletes 'top)
(setq dired-recursive-copies 'top)
(setq dired-listing-switches "-lhB")
(setq dired-guess-shell-alist-user
      '(("\\.jpe?g\\'" "display")
        ("\\.eps\\'" "display")
        ("\\.png\\'" "display")
        ("\\.gif\\'" "display")
        ("\\.pdf\\'" "xdg-open")
        ("\\.ps\\'" "evince")
        ("\\.xlsx?\\'" "libreoffice")
        ("\\.ods\\'" "libreoffice")
        ("\\.pptx?\\'" "libreoffice")
        ("\\.gnumeric\\'" "gnumeric")
        ("\\.docx?\\'" "libreoffice")
        ("\\.odt\\'" "libreoffice")))
(defun dired-do-shell-command-in-background (command)
  "In dired, run COMMAND in background on the file or directory on this line."
  (interactive
   (list (dired-read-shell-command "& on %s: " nil (list (dired-get-filename)))))
  (call-process command nil 0 nil (dired-get-filename)))
(with-eval-after-load 'dired
  (require 'dired-x)
  (define-key dired-mode-map (kbd "M-o") #'other-window)
  (define-key dired-mode-map (kbd "&") #'dired-do-shell-command-in-background)
  (define-key dired-mode-map (kbd "k") #'dired-kill-subdir))

;; ispell
(setq ispell-dictionary "english")
(with-eval-after-load 'ispell
  (setq ispell-tex-skip-alists
        (list
         (append
          (car ispell-tex-skip-alists)
          '(("\\\\cite"            ispell-tex-arg-end)
            ("\\\\citep"           ispell-tex-arg-end)
            ("\\\\nocite"          ispell-tex-arg-end)
            ("\\\\includegraphics" ispell-tex-arg-end)
            ("\\\\bibliography"    ispell-tex-arg-end)
            ("\\\\ref"             ispell-tex-arg-end)
            ("\\\\web"             ispell-tex-arg-end)
            ("\\\\code"            ispell-tex-arg-end)
            ("\\\\label"           ispell-tex-arg-end)))
         (cadr ispell-tex-skip-alists))))

;; colors
(load "cd-colors" nil t)
