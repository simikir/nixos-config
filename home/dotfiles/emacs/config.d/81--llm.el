;;; -*- lexical-binding: t; -*-

; * agent shell
(use-package agent-shell
  :general
  (general-def-leader
    "r l" 'agent-shell)

  :config
  (setq agent-shell-preferred-agent-config 'opencode)

  (general-def 'agent-shell-mode-map
    "RET" 'newline
    "C-c C-c" 'shell-maker-submit
    "C-c C-k" 'agent-shell-interrupt)

  (general-def 'agent-shell-ui-fragment-map
    "TAB" 'agent-shell-ui-toggle-fragment
    "<backtab>" 'agent-shell-ui-toggle-all-fragments))

