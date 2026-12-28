;; Package setup.  org, use-package, dired-x, tab-bar etc. are built in.
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(setq package-selected-packages
      '(ess magit graphviz-dot-mode groovy-mode adaptive-wrap
        auctex markdown-mode yasnippet iedit))

(package-initialize)

;; Install anything missing (refreshes the archive list only when needed).
(let ((missing (seq-remove #'package-installed-p package-selected-packages)))
  (when missing
    (package-refresh-contents)
    (dolist (p missing)
      (condition-case err
          (package-install p)
        (error (message "Could not install %s: %s" p (error-message-string err)))))))
