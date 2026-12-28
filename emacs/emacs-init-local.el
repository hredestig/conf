(add-to-list 'default-frame-alist '(font . "DejaVu Sans Mono-10"))

(defvar prefix (file-name-as-directory
                (expand-file-name "lisp" user-emacs-directory))
  "Directory with local, non-package elisp.")
(add-to-list 'load-path prefix)
