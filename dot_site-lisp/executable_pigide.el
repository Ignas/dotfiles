(load-library "vtags")
(require 'flymake)

(defvar *pigide-active-project*)

(defun pigide-ensure-project ()
  (if *pigide-active-project*
      *pigide-active-project*
      (pigide-select-project)))

(defun pigide-select-project ()
  (interactive)
  (setq *pigide-active-project*
        (expand-file-name
         (read-directory-name "Select active project:"
                              default-directory))))

(defvar pigide-test-command "test")
(defvar pigide-test-history nil)
(defun pigide-test ()
  (interactive)
  (let ((command
         (read-from-minibuffer "Test command: "
                               pigide-test-command nil nil
                               (if (equal (car pigide-test-history) pigide-test-command)
                                   '(pigide-test-history . 1)
                                   'pigide-test-history))))
    (if (file-exists-p (format "%s/bin/%s" (pigide-ensure-project) command))
        (compile (format "cd %s && bin/%s" (pigide-ensure-project) command) t)
      (if (file-exists-p (format "%s/env/bin/%s" (pigide-ensure-project) command))
          (compile (format "cd %s && env/bin/%s" (pigide-ensure-project) command) t)
        (compile (format "cd %s && %s" (pigide-ensure-project) command) t)))
    (setq pigide-test-command command)))

(defvar pigide-compile-command "git grep -n ")
(defvar pigide-compile-history nil)
(defun pigide-compile ()
  (interactive)
  (let ((command
         (read-from-minibuffer "Compile command: "
                               pigide-compile-command nil nil
                               (if (equal (car pigide-compile-history) pigide-compile-command)
                                   '(pigide-compile-history . 1)
                                   'pigide-compile-history))))
    (let ((default-directory (pigide-ensure-project))
          (compilation-environment '("PAGER=" "GIT_PAGER=")))
      (compile (format "%s" command) t))
    (setq pigide-compile-command command)))

(defun flymake-pyflakes-init ()
  (let* ((temp-file (flymake-init-create-temp-buffer-copy
                     'flymake-create-temp-inplace))
         (local-file (file-relative-name
                      temp-file
                      (file-name-directory buffer-file-name))))
    (message (format "%s flaking" local-file))
    (list "/Users/ignas/Uber/.pyenvs/flake8/bin/flake8" (list "--max-line-length=100" local-file))))


(defun show-fly-err-at-point ()
  "If the cursor is sitting on a flymake error, display the message in the minibuffer"
  (interactive)
  (let ((line-no (line-number-at-pos)))
    (dolist (elem flymake-err-info)
      (if (eq (car elem) line-no)
          (let ((err (car (second elem))))
            (message "%s" (flymake-ler-text err)))))))


(when (load "flymake" t)
  ;; (add-to-list 'flymake-allowed-file-name-masks
  ;;              '("\\.py\\'" flymake-pyflakes-init))
  (add-hook 'post-command-hook 'show-fly-err-at-point))


(defun pigide-setup ()
  )

(provide 'pigide)
