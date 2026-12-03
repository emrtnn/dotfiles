
;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
;;
;; Only what Doom does not already do. Changes here need no `doom sync'.

(setq user-full-name "emrtnn"
      user-mail-address "emrtnn@proton.me")

;;; Look

(setq doom-theme 'caelus                ; themes/caelus-theme.el
      doom-font (font-spec :family "IoskeleyMono Nerd Font" :size 17)
      display-line-numbers-type 'relative
      scroll-margin 8)

;; Cursor colour per evil state, matching the modeline indicator.
(setq evil-normal-state-cursor   '(box "#ef934d")
      evil-insert-state-cursor   '(bar "#72ca68")
      evil-visual-state-cursor   '(box "#e28dc6")
      evil-replace-state-cursor  '(hbar "#f16e65")
      evil-operator-state-cursor '(hollow "#efbf71"))

;; Dashboard: hydra banner instead of the Doom logo, and no GitHub footer.
(defun my-dashboard-banner ()
  (propertize
   (string-join
    '("⣴⣶⣤⡤⠦⣤⣀⣤⠆     ⣈⣭⣿⣶⣿⣦⣼⣆"
      "    ⠉⠻⢿⣿⠿⣿⣿⣶⣦⠤⠄⡠⢾⣿⣿⡿⠋⠉⠉⠻⣿⣿⡛⣦"
      "          ⠈⢿⣿⣟⠦ ⣾⣿⣿⣷    ⠻⠿⢿⣿⣧⣄"
      "           ⣸⣿⣿⢧ ⢻⠻⣿⣿⣷⣄⣀⠄⠢⣀⡀⠈⠙⠿⠄"
      "          ⢠⣿⣿⣿⠈    ⣻⣿⣿⣿⣿⣿⣿⣿⣿⣛⣳⣤⣀⣀"
      "   ⢠⣧⣶⣥⡤⢄ ⣸⣿⣿⠘  ⢀⣴⣿⣿⡿⠛⣿⣿⣧⠈⢿⠿⠟⠛⠻⠿⠄"
      "  ⣰⣿⣿⠛⠻⣿⣿⡦⢹⣿⣷   ⢊⣿⣿⡏  ⢸⣿⣿⡇ ⢀⣠⣄⣾⠄"
      " ⣠⣿⠿⠛ ⢀⣿⣿⣷⠘⢿⣿⣦⡀ ⢸⢿⣿⣿⣄ ⣸⣿⣿⡇⣪⣿⡿⠿⣿⣷⡄"
      " ⠙⠃   ⣼⣿⡟  ⠈⠻⣿⣿⣦⣌⡇⠻⣿⣿⣷⣿⣿⣿ ⣿⣿⡇ ⠛⠻⢷⣄"
      "      ⢻⣿⣿⣄   ⠈⠻⣿⣿⣿⣷⣿⣿⣿⣿⣿⡟ ⠫⢿⣿⡆"
      "       ⠻⣿⣿⣿⣿⣶⣶⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⢀⣀⣤⣾⡿⠃")
    "\n")
   'face '+dashboard-banner))

(setq +dashboard-ascii-banner-fn #'my-dashboard-banner)
(remove-hook '+dashboard-functions #'+dashboard-widget-footer)

;;; Dired

;; Doom's dired runs through dirvish, which sets `dired-hide-details-mode'
;; itself from `dirvish-hide-details' (Doom: full-frame and side only).
(after! dirvish
  (setq dirvish-hide-details t))

;;; Editing

;; Reload a buffer as soon as its file changes on disk, so edits made by a
;; coding agent show up while the buffer is visible. Doom alone only checks
;; when you switch buffer, window or frame.
(after! autorevert
  (setq auto-revert-use-notify t        ; Doom turns this off
        auto-revert-avoid-polling t))   ; notifications only, no 5s polling
(global-auto-revert-mode 1)

;; Projects live in ~/Projects/<group>/<repo>.
(after! projectile
  (setq projectile-project-search-path '(("~/Projects" . 2))
        projectile-enable-caching nil))

;; These files are symlinks into ~/dotfiles, which Emacs 31 does not trust,
;; so without this there are no elisp diagnostics in my own config.
(add-to-list 'trusted-content "~/dotfiles/")

;; Set evil-snipe to the whole buffer
(setq evil-snipe-scope 'buffer)

;; evil-snipe now defines the obsolete `evil-snipe-mode-map' alias before its
;; globalized modes, so `define-minor-mode' gives the global `evil-snipe-mode'
;; (on in every buffer) the local keymap. Snipe's s/S then shadow magit's
;; stage keys despite `evil-snipe-disabled-modes'. Drop those global entries.
(after! evil-snipe
  (setq minor-mode-map-alist
        (assq-delete-all 'evil-snipe-mode
                         (assq-delete-all 'evil-snipe-override-mode minor-mode-map-alist))))

;;; Languages
;; C: without a compile_commands.json clangd parses .h files as C++.
(set-eglot-client! '(c-mode c-ts-mode)
                   '("clangd" :initializationOptions
                     (:fallbackFlags ["-xc" "-std=gnu23"])))

;; Rust: diagnostics from clippy instead of `cargo check'.
(setq rustic-lsp-check-command "clippy")

;; Lua: Doom's server command expects lua-language-server unpacked in its own
;; data dir. Mine is on PATH, so replace it once Doom has registered its own.
(after! (:or lua-mode lua-ts-mode)
  (set-eglot-client! '(lua-mode lua-ts-mode) '("lua-language-server")))

;; CMake: Doom only hooks the server up when the non-tree-sitter cmake-mode
;; loads, which never happens once cmake-ts-mode is in use.
(add-hook 'cmake-ts-mode-local-vars-hook #'lsp! 'append)

;; Systemd units: the mode comes from packages.el, the server is systemd-lsp.
(set-eglot-client! 'systemd-mode '("systemd-lsp"))
(add-hook 'systemd-mode-local-vars-hook #'lsp! 'append)

;; Solidity with Foundry.
(load! "+solidity")

;;; Formatting on save
;; Only where I do not use the formatter Doom picks by default.

(set-formatter! 'ruff :modes '(python-mode python-ts-mode))

(set-formatter! 'alejandra '("alejandra" "--quiet" "-")
  :modes '(nix-mode nix-ts-mode))

;; C: LLVM style with left-aligned pointers, unless the project has its own
;; .clang-format.
(set-formatter! 'clang-format
  '("clang-format" "-assume-filename"
    (or (apheleia-formatters-local-buffer-file-name)
        (apheleia-formatters-mode-extension)
        ".c")
    (unless (locate-dominating-file default-directory ".clang-format")
      "--style={BasedOnStyle: LLVM, PointerAlignment: Left}")))

;; CMake: 2-space indent, unless the project has its own .gersemirc.
(set-formatter! 'gersemi
  '("gersemi"
    (unless (locate-dominating-file default-directory ".gersemirc")
      '("--indent" "2"))
    "-")
  :modes '(cmake-mode cmake-ts-mode))

;;; Spell check: English and Spanish at the same time

(setq ispell-dictionary "en")

(add-hook! 'spell-fu-mode-hook
  (defun my-spell-add-spanish-h ()
    (spell-fu-dictionary-add (spell-fu-get-ispell-dictionary "es"))
    (spell-fu-dictionary-add
     (spell-fu-get-personal-dictionary
      "es-personal" (expand-file-name "ispell/es.pws" doom-data-dir)))))

;;; Notes (org)
;; Everything else is Doom's :lang org defaults.
;; SPC n n n  quick note into inbox.org
;; SPC n F    open or create a note, e.g. books/dune.org, learning/rust.org
;; SPC n f    find a note    SPC n s  search all notes

(setq org-directory "~/org/"
      +org-capture-notes-file "inbox.org")   ; Doom's default is notes.org

;; New files in books/ and learning/ start from snippets/org-mode/__book and
;; __learning: TAB through title, author, tags.
(set-file-template! "/Org/books/[^/]+\\.org\\'" :trigger "__book" :mode 'org-mode)
(set-file-template! "/Org/learning/[^/]+\\.org\\'" :trigger "__learning" :mode 'org-mode)

;;; TERMINAL

;; Redirect visual commands to ghostel
(use-package! ghostel-eshell
  :hook (eshell-load . ghostel-eshell-visual-command-mode))

;; Add items to the default eshell visual commands lists

(after! em-term
  (dolist (cmd '("btop" "nvim" "lazygit" "lazydocker" "tuicr" "yazi"))
    (add-to-list 'eshell-visual-commands cmd)))

;;; AI AGENTS (SPC o p)
;; Agents run their own TUI in ghostel, one buffer per project, in a vertical
;; split on the right about a third of the width. Autolith's TUI evaluates Lisp
;; typed at its prompt.

(defun ai--agent-buffer-name (agent &optional root)
  "Return the ghostel buffer name of AGENT for project ROOT."
  (format "*%s:%s*" agent
          (abbreviate-file-name (or root (doom-project-root) default-directory))))

;; In ghostel's semi-char mode C-SPC falls through to Emacs and sets the mark,
;; and under evil with corfu it runs `completion-at-point'. The agent TUIs use
;; C-SPC themselves, so in their buffers it goes to the terminal while ghostel
;; takes live input. In copy and Emacs modes it still sets the mark.

(defun ai--ghostel-live-input-command (command)
  "Return COMMAND when the ghostel buffer is taking live terminal input."
  (and (memq (bound-and-true-p ghostel--input-mode) '(semi-char char))
       command))

(defvar ai-agent-keys-mode-map
  (let ((map (make-sparse-keymap))
        (send '(menu-item "" ghostel--send-event
                :filter ai--ghostel-live-input-command)))
    (define-key map (kbd "C-SPC") send)
    (define-key map (kbd "C-@") send)   ; C-SPC in a TTY frame
    map)
  "Keys sent to an agent's terminal ahead of evil and global bindings.")

(defvar ai--agent-keys-emulation-alist
  `((ai-agent-keys-mode . ,ai-agent-keys-mode-map))
  "Emulation alist that puts `ai-agent-keys-mode-map' ahead of evil's maps.")

(define-minor-mode ai-agent-keys-mode
  "Send the keys of `ai-agent-keys-mode-map' to the agent's terminal."
  :lighter nil
  (when ai-agent-keys-mode
    ;; Evil installs its maps in `emulation-mode-map-alists' too; stay first.
    (setq emulation-mode-map-alists
          (cons 'ai--agent-keys-emulation-alist
                (delq 'ai--agent-keys-emulation-alist emulation-mode-map-alists)))))

(defun ai--ghostel-agent (agent program &optional environment)
  "Open AGENT running PROGRAM in ghostel in a vertical split, rooted at the project.
ENVIRONMENT is a list of \"NAME=VALUE\" strings for PROGRAM.
Reuses the buffer for the project if it is still running."
  (require 'ghostel)
  (let* ((root (or (doom-project-root) default-directory))
         (name (ai--agent-buffer-name agent root))
         (buf  (get-buffer name)))
    ;; A leftover from a failed start is not a terminal: throw it away.
    (when (and buf (not (eq (buffer-local-value 'major-mode buf) 'ghostel-mode)))
      (kill-buffer buf)
      (setq buf nil))
    (if-let* ((win (and buf (get-buffer-window buf))))
        (select-window win)
      (select-window (split-window-right (- (floor (* 0.35 (window-total-width))))))
      (if buf
          (switch-to-buffer buf)
        (setq buf (get-buffer-create name))
        (with-current-buffer buf
          (setq default-directory root))
        (switch-to-buffer buf)
        (let ((ghostel-environment (append environment ghostel-environment)))
          (ghostel-exec buf program))
        ;; After `ghostel-exec': entering `ghostel-mode' kills local modes.
        (with-current-buffer buf
          (ai-agent-keys-mode 1))))))

(defun ai--ghostel-agent-kill (agent)
  "Kill the AGENT buffer for the current project and quit its window.
When called from inside an AGENT buffer, kill that one."
  (let ((buf (if (string-prefix-p (format "*%s:" agent) (buffer-name))
                 (current-buffer)
               (get-buffer (ai--agent-buffer-name agent)))))
    (if (not (buffer-live-p buf))
        (message "No %s buffer for this project" agent)
      (let ((win (get-buffer-window buf)))
        ;; Don't prompt about the running process.
        (when-let* ((proc (get-buffer-process buf)))
          (set-process-query-on-exit-flag proc nil))
        (kill-buffer buf)
        (when (and (window-live-p win) (not (one-window-p t)))
          (delete-window win))))))

;;;; Autolith

(defun ai--emacs-server-variable ()
  "Start the Emacs server when needed and return AUTOLITH_EMACS_SERVER=SOCKET.
With it Autolith gets its Emacs tools."
  (require 'server)
  (unless (server-running-p)
    (server-start))
  (if server-use-tcp
      (user-error "Autolith's Emacs tools need a local-socket server; unset `server-use-tcp'")
    (concat "AUTOLITH_EMACS_SERVER=" (expand-file-name server-name server-socket-dir))))

(defun ai/autolith-agent ()
  "Open the Autolith TUI for the project in ghostel."
  (interactive)
  (ai--ghostel-agent "autolith" (or (executable-find "autolith") "autolith")
                     (list (ai--emacs-server-variable))))

(defun ai/autolith-agent-kill ()
  "Kill the Autolith buffer for the current project."
  (interactive)
  (ai--ghostel-agent-kill "autolith"))

;;;; Keys
;; SPC o p  Autolith: a open, k kill

(map! :leader
      (:prefix-map ("o p" . "Autolith")
       :desc "Open Autolith" "a" #'ai/autolith-agent
       :desc "Kill Autolith" "k" #'ai/autolith-agent-kill))
