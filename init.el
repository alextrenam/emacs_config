;;; -*- lexical-binding: t; -*-

(setq inhibit-startup-message t		; Don't show the splash screen
      visible-bell nil)			; Flashes to replace beep sound for illegal actions

(setq make-backup-files nil)            ; Don't make backup (~) files

;; Navigation
(windmove-default-keybindings)		; Swtich window with SHIFT + ARROWS

;; General Emacs UI
(menu-bar-mode -1)			; Show menu bar
(tool-bar-mode -1)			; Show tool bar
(scroll-bar-mode 1)			; Show scroll bar
(set-fringe-mode 15)			; Side padding

;; Theme choice
(load-theme 'deeper-blue)

;; Useful visual aids
(global-display-line-numbers-mode 1)	; Display line numbers

;; SHOULD SET A HOOK SO THAT LINE NUMBERS DON'T SHOW IN E.G. SHELL MODE

(column-number-mode 1) 			; Column numbers
(global-hl-line-mode 1)			; Highlight the current line
(blink-cursor-mode 1)			; Blink the cursor (10 blinks then static)

;; Display max character line
(setq-default fill-column 80)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)
(add-hook 'text-mode-hook #'display-fill-column-indicator-mode)

;; ;; Highlight text that goes over max character line
;; (setq whitespace-style '(face lines-tail))
;; (add-hook 'prog-mode-hook #'whitespace-mode)
;; (add-hook 'text-mode-hook #'whitespace-mode)
;; (custom-set-faces
;;  '(whitespace-line ((t (:background "#ffc1cc" :foreground "red")))))

;; Fonts
(set-face-attribute 'default nil :font "Fira Code Retina" :height 130)
(when (member "Symbols Nerd Font Mono" (font-family-list))
  (set-fontset-font t 'unicode "Symbols Nerd Font Mono" nil 'prepend))

;; Initialise package sources
(require 'package)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
			 ("org" . "https://orgmode.org/elpa/")
			 ("elpa" . "https://elpa.gnu.org/packages/")))

(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; Initialise use-package for easy package installation
(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t) ; Make sure packages to be used are downloaded

;; Make hex codes the colour they represent
(use-package rainbow-mode
  :config
  (add-hook 'after-change-major-mode-hook #'rainbow-mode))

;; Make it easier to see which parantheses match
(use-package rainbow-delimiters
  :init (rainbow-delimiters-mode 1))

;; WOULD BE USEFUL TO SORT THE ABOVE SO IT WORKS IN LATEX

;; Vertical lines to show matching indents
(use-package indent-bars
  :hook (prog-mode . indent-bars-mode))

(use-package which-key
  :init (which-key-mode)
  :diminish which-key-mode
  :config (setq which-key-idle-delay 0.3))

;; Fast searching (ripgrep)
(use-package rg)

;; Improved navigation (e.g. visual autocomplete, fuzzy find) in minibuffer
(use-package vertico
  :init (vertico-mode 1))

;; Frequently used entries appear first
(use-package prescient
  :config (prescient-persist-mode 1))

;; Frequently used entries appear first
(use-package vertico-prescient
  :after (vertico prescient)
  :config
  ;; Let vertico use prescient only for sorting
  (setq vertico-prescient-enable-filtering nil)
  (vertico-prescient-mode 1))

;; Improved fuzzy finding
(use-package orderless
  :init (setq  completion-styles '(orderless)
	       completion-category-defaults nil
	       completion-category-overrides '((file (styles . (partial-completion))))
	       orderless-component-matching-styles '(orderless-prefixes orderless-literal orderless-regexp)))

;; Adds extra information to results when finding things (e.g. file size, modified)
(use-package marginalia
  :init (marginalia-mode 1))

;; Improved fuzzy searching and file finding
(use-package consult)
(global-set-key (kbd "C-s") #'consult-line)
(global-set-key (kbd "C-x b") #'consult-buffer)
(global-set-key (kbd "M-y") #'consult-yank-pop)

;; Dired uses the same buffer when navigating
(put 'dired-find-alternate-file 'disabled nil)

(with-eval-after-load 'dired
  (define-key dired-mode-map (kbd "RET") 'dired-find-alternate-file)
  (define-key dired-mode-map (kbd "^")
    (lambda () (interactive) (find-alternate-file ".."))))


;; Terminal emulator inside Emacs
(use-package vterm)

;; CSV files
(use-package csv-mode
  :ensure t
  :mode "\\.csv\\'"
  :hook (csv-mode . csv-align-mode))

;; Git
(use-package magit)

;; Mode line customisation
(use-package doom-modeline
  :init (doom-modeline-mode 1)
  :custom ((doom-modeline-height 15)))

;; LaTeX stuff
(use-package auctex)
(setq TeX-engine 'xetex)
(setq TeX-PDF-mode t)
;; Force xelatex to always run on C-c C-c
(setq TeX-command-force "LaTeX")
(setq TeX-command-default "LaTeX")

;; Python LSP server stuff
(add-hook 'python-mode-hook #'eglot-ensure)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
	       '(python-mode .
			     ;; Pyright for type errors and completions
			     ("pyright-langserver" "--stdio")
			     ;; Ruff for style and lint warnings
			     ; ("ruff-lsp")
			     )
	       )
  )

;; C++ LSP server stuff
(add-hook 'c++-mode-hook #'eglot-ensure)

;; Rust
(use-package rust-mode)

(add-hook 'rust-mode-hook #'eglot-ensure)

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(rust-mode . ("rust-analyzer"))))

;; Astro
(use-package astro-ts-mode
  :mode "\\.astro\\'")

(setq treesit-language-source-alist
      '((astro "https://github.com/virchau13/tree-sitter-astro")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript"
                    "master"
                    "typescript/src")))

;; Org mode
(use-package org-modern
  :hook (org-mode . org-modern-mode))

(add-hook 'org-mode-hook #'variable-pitch-mode)
(use-package mixed-pitch
  :hook (org-mode . mixed-pitch-mode))

(setq org-startup-with-latex-preview t)
(use-package org-fragtog
  :hook (org-mode . org-fragtog-mode))

(use-package org-roam
  :custom
  (org-roam-directory "~/Repos/dnd") ; your notes folder
  :config
  (org-roam-db-autosync-mode))

;; Opens a live graph in browser
(use-package org-roam-ui
  :after org-roam
  :hook (org-roam . org-roam-ui-mode))


(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(auth-source-save-behavior nil)
 '(package-selected-packages
   '(astro-ts-mode auctex consult csv-mode doom-modeline indent-bars magit marginalia
		   mixed-pitch orderless org-fragtog org-modern org-roam org-roam-ui
		   rainbow-delimiters rainbow-mode rg rust-mode
		   vertico-prescient vterm))
 '(safe-local-variable-values '((TeX-master . BAIL_2024) (TeX-master . t))))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
