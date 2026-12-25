;;; sklatex.el --- sklatex                           -*- lexical-binding: t; -*-

;; Author: simonkir

;;; Code:

(require 'subr-x)

; * variables
(defvar sklatex-do-linebreak-conversion t "if non-nil, attempt linebreak conversion")
(defvar sklatex-do-symbol-alignment t "if non-nil, attempt symbol alignment")
(defvar sklatex-do-subscript-conversion nil "if non-nil, attempt subscript conversion")

(defvar sklatex-standard-math-symbol-width 2 "standard width (in chars) of mathematical symbol in latex notation")
(defvar sklatex-search-limit 30 "backwards / forwards search limit")

(defvar sklatex-aligned-symbols
      '("=" "\\\\neq" "\\\\approx" "\\\\overset{!}{=}"
        ">" "<" "\\\\leq" "\\\\geq" ;; "\\\\le" "\\\\ge"
        ;; "\\\\rightleftharpoons" "\\\\longrightarrow"
        ) "alist of aligned symbols (see symbol alignment)")

; * minor mode definition
(define-minor-mode sklatex-mode
  "skLaTeX mode"
  :lighter " skLaTeX"
  :keymap (make-sparse-keymap)
  (when sklatex-mode
    (add-hook 'post-self-insert-hook #'sklatex-try-linebreak-conversion nil 'local)
    (add-hook 'post-self-insert-hook #'sklatex-try-symbol-alignment nil 'local)
    (add-hook 'post-self-insert-hook #'sklatex-try-subscript-conversion nil 'local)
    (message "sklatex-mode enabled"))
  (unless sklatex-mode
    (remove-hook 'post-self-insert-hook #'sklatex-try-linebreak-conversion 'local)
    (remove-hook 'post-self-insert-hook #'sklatex-try-symbol-alignment 'local)
    (remove-hook 'post-self-insert-hook #'sklatex-try-subscript-conversion 'local)
    (message "sklatex-mode disabled")))

; * helper functions
(defun sklatex-in-latex-p ()
  "slightly tweaked `texmathp'. ignores inline math, allows empty lines."
  (save-excursion
    (while (looking-at-p "^$")
      (backward-char))
    (and (texmathp)
         (not (member (car texmathp-why)
                      '("$"
                        "Org mode embedded math"
                        "cdlatex-math-symbol in org-mode"))))))


(defun sklatex--backwards-search-limit ()
  (- (point) sklatex-search-limit))

; * main functionality
; ** linebreak
(defun sklatex--linebreak-insert-in-line-before ()
  (save-excursion
    (let ((line-move-visual nil))
      (previous-line)
      (end-of-line)
      (unless (member (char-before (point)) '(?\s ?\n))
        (insert " "))
      (insert "\\\\"))))

(defun sklatex--linebreak-delete ()
  (let ((linebreak-re "\\\\\\\\"))
    (unless (looking-at-p linebreak-re)
      (re-search-backward linebreak-re) (sklatex--backwards-search-limit))
    (delete-char 2)
    (when (member (char-before (point)) '(?\s))
      (delete-char -1))))

(defun sklatex-try-linebreak-conversion ()
  (when (and sklatex-do-linebreak-conversion
             (sklatex-in-latex-p))
    (unless (save-excursion
              (let ((line-move-visual nil))
                (previous-line)
                (beginning-of-line)
                (looking-at-p ".*\\(\\\\end\\|\\\\begin\\|\\\\\\\\\\)")))
              (sklatex--linebreak-insert-in-line-before))))

; ** equality alignment
(defun sklatex--current-line-aligned-p ()
  (save-excursion
    (beginning-of-line)
    (looking-at-p "^.*&.*$")))

(defun sklatex--goto-beginning-of-symbol ()
  (skip-chars-backward "[:alnum:]^_{}+-\\\\" (sklatex--backwards-search-limit)))

(defun sklatex--indent-symbol ()
  (let (symbol-length
        (point-eos (point)))
    (sklatex--goto-beginning-of-symbol)
    (setq symbol-length (- point-eos (point)))
    (let ((point-bol (save-excursion (beginning-of-line) (point))))
      (let ((needed-indentation (- (+ LaTeX-indent-level sklatex-standard-math-symbol-width) (- (point) point-bol))))
        (dotimes (_ needed-indentation)
          (insert " "))))
    (forward-char symbol-length)))

(defun sklatex--insert-alignment-around-symbol ()
  (save-excursion
    (sklatex--goto-beginning-of-symbol)
    (insert "&"))
  (insert "&"))

(defun sklatex--delete-alignment-operators ()
  (dotimes (_ 2)
    (unless (looking-at-p "&")
      (re-search-backward "&" (sklatex--backwards-search-limit)))
    (delete-char 1)))

(defun sklatex-try-symbol-alignment ()
  (when (and sklatex-do-symbol-alignment
             (sklatex-in-latex-p)
             (not (sklatex--current-line-aligned-p)))
    (let ((do-align nil))
      (save-excursion
        (sklatex--goto-beginning-of-symbol)
        (dolist (element sklatex-aligned-symbols)
          (when (looking-at-p element)
            (setq do-align t))))
      (when do-align
        (sklatex--indent-symbol)
        (sklatex--insert-alignment-around-symbol)))))

; ** subscript conversion
(defun sklatex--input-to-subscript ()
  "wrap previous char as subscript"
  (left-char)
  (insert "_{")
  (right-char)
  (insert "}")
  (left-char))

(defun sklatex--delete-supersubscript ()
  "user-invoked command to delete unwanted subscript that was inserted automatically"
  (let ((supersubscript-re "[_^]{?.+}?"))
    (unless (looking-at-p supersubscript-re)
      (re-search-backward supersubscript-re (sklatex--backwards-search-limit)))
    ;; delete super-/subscript operator
    (delete-char 1)
    ;; delete surrounding braces
    (when (looking-at-p "{")
      (delete-char 1)
      (re-search-forward "}")
      (delete-backward-char 1))))

(defun sklatex-try-subscript-conversion ()
  "determine which subscript conversion should be done and execute said conversion"
  (when (and sklatex-do-subscript-conversion
             (sklatex-in-latex-p))
    (let* ((end (point))
           (beg (save-excursion (skip-chars-backward "[:alnum:]^_{}+-\\\\" (sklatex--backwards-search-limit)) (point)))
           (symbol (buffer-substring beg end)))
      (cond
       ((and (not (string-match "[_^]" symbol))
             (>= (length symbol) sklatex-standard-math-symbol-width))
        ;; (eq 0 (string-match "[[:alpha:]\\][[:alnum:]]*" symbol)))
        (sklatex--input-to-subscript))))))

; ** fraction conversion
(defun sklatex--fraction-command-char-p (c)
  (or (and (>= c ?a) (<= c ?z))
      (and (>= c ?A) (<= c ?Z))
      (eq c ?@)))

(defun sklatex--fraction-word-char-p (c)
  (or (sklatex--fraction-command-char-p c)
      (and (>= c ?0) (<= c ?9))
      (eq c ?.)))

(defun sklatex--fraction-whitespace-p (c)
  (memq c '(?\s ?\t ?\n ?\r)))

(defun sklatex--fraction-escaped-p (s pos)
  "Return non-nil if char at POS in S is backslash-escaped."
  (let ((n 0) (i (1- pos)))
    (while (and (>= i 0) (eq (aref s i) ?\\))
      (setq n (1+ n) i (1- i)))
    (= (% n 2) 1)))

(defun sklatex--fraction-match-paren-forward (s start)
  "Return index after the `)' matching the `(' at START in S."
  (let ((len (length s)) (pos start) (depth 0) result)
    (while (and (< pos len) (null result))
      (let ((c (aref s pos)))
        (cond
         ((and (eq c ?\\) (< (1+ pos) len))
          (setq pos (+ pos 2)))
         ((eq c ?\()
          (setq depth (1+ depth) pos (1+ pos)))
         ((eq c ?\))
          (setq depth (1- depth))
          (if (= depth 0)
              (setq result (1+ pos))
            (setq pos (1+ pos))))
         (t (setq pos (1+ pos))))))
    result))

(defun sklatex--fraction-match-paren-backward (s close)
  "Return index of the `(' matching the `)' at CLOSE in S."
  (let ((pos close) (depth 0) result)
    (while (and (>= pos 0) (null result))
      (let ((c (aref s pos)))
        (unless (sklatex--fraction-escaped-p s pos)
          (cond
           ((eq c ?\)) (setq depth (1+ depth)))
           ((eq c ?\()
            (setq depth (1- depth))
            (when (= depth 0) (setq result pos))))))
      (setq pos (1- pos)))
    result))

(defun sklatex--fraction-match-brace-forward (s start)
  "Return index after the `}' matching the `{' at START in S."
  (let ((len (length s)) (pos start) (depth 0) result)
    (while (and (< pos len) (null result))
      (let ((c (aref s pos)))
        (cond
         ((eq c ?\\) (setq pos (min len (+ pos 2))))
         ((eq c ?{) (setq depth (1+ depth) pos (1+ pos)))
         ((eq c ?\})
          (setq depth (1- depth))
          (if (= depth 0)
              (setq result (1+ pos))
            (setq pos (1+ pos))))
         (t (setq pos (1+ pos))))))
    result))

(defun sklatex--fraction-scan-command-forward (s pos)
  "Scan a LaTeX command starting at backslash POS in S."
  (let ((len (length s)))
    (when (< (1+ pos) len)
      (let ((p (1+ pos)))
        (if (sklatex--fraction-command-char-p (aref s p))
            (progn
              (while (and (< p len)
                          (sklatex--fraction-command-char-p (aref s p)))
                (setq p (1+ p)))
              p)
          (1+ p))))))

(defun sklatex--fraction-scan-atom-forward (s start)
  "Return end index of atom-with-scripts starting at START in S."
  (let ((len (length s))
        (pos start)
        (base-end nil))
    (when (< pos len)
      (let ((c (aref s pos)))
        (setq base-end
              (cond
               ((eq c ?\\) (sklatex--fraction-scan-command-forward s pos))
               ((eq c ?{) (sklatex--fraction-match-brace-forward s pos))
               ((sklatex--fraction-word-char-p c)
                (let ((p pos))
                  (while (and (< p len)
                              (sklatex--fraction-word-char-p (aref s p)))
                    (setq p (1+ p)))
                  p))))))
    (when base-end
      (setq pos base-end)
      (let ((valid t))
        (while (and valid (< pos len) (memq (aref s pos) '(?^ ?_)))
          (setq pos (1+ pos))
          (cond
           ((>= pos len) (setq valid nil))
           ((eq (aref s pos) ?{)
            (let ((end (sklatex--fraction-match-brace-forward s pos)))
              (if end (setq pos end) (setq valid nil))))
           ((eq (aref s pos) ?\\)
            (let ((end (sklatex--fraction-scan-command-forward s pos)))
              (if end (setq pos end) (setq valid nil))))
           ((or (sklatex--fraction-whitespace-p (aref s pos))
                (memq (aref s pos)
                      '(?\( ?\) ?\[ ?\] ?\{ ?\} ?/ ?^ ?_ ?+ ?- ?* ?= ?, ?\;)))
            (setq valid nil))
           (t (setq pos (1+ pos)))))
        (when valid pos)))))

(defun sklatex--fraction-scan-atom-backward (s end)
  "Return start index of atom-with-scripts ending at END in S."
  (let ((i 0) (start nil))
    (while (< i end)
      (let ((fend (sklatex--fraction-scan-atom-forward s i)))
        (when (and (null start) fend (= fend end))
          (setq start i)))
      (setq i (1+ i)))
    start))

(defun sklatex--fraction-top-level-slashes (s)
  "Return indices of top-level `/` characters in S."
  (let ((i 0) (len (length s)) (depth 0) (result nil))
    (while (< i len)
      (let ((c (aref s i)))
        (cond
         ((eq c ?\\) (setq i (min len (+ i 2))))
         ((eq c ?%) (setq i (or (string-match "\n" s i) len)))
         ((memq c '(?\{ ?\( ?\[))
          (setq depth (1+ depth) i (1+ i)))
         ((memq c '(?\} ?\) ?\]))
          (setq depth (max 0 (1- depth)) i (1+ i)))
         ((and (eq c ?/) (= depth 0))
          (push i result) (setq i (1+ i)))
         (t (setq i (1+ i))))))
    (nreverse result)))

(defun sklatex--fraction-strip-outer-parens (s)
  "Strip one outer balanced pair of parens from S, if present."
  (let ((s (string-trim s)))
    (if (and (> (length s) 0) (eq (aref s 0) ?\())
        (let ((end (sklatex--fraction-match-paren-forward s 0)))
          (if (and end (= end (length s)))
              (string-trim (substring s 1 (1- end)))
            s))
      s)))

(defun sklatex--fraction-parse-point-mode (s k)
  "Parse minimal fraction around slash at K in S.
Return (START END NUM DEN), or nil."
  (when (and (> k 0) (< (1+ k) (length s))
             (not (sklatex--fraction-whitespace-p (aref s (1- k))))
             (not (sklatex--fraction-whitespace-p (aref s (1+ k)))))
    (let* ((left-char (aref s (1- k)))
           (right-char (aref s (1+ k)))
           (num (if (eq left-char ?\))
                    (let ((open (sklatex--fraction-match-paren-backward s (1- k))))
                      (when open
                        (cons open
                              (string-trim (substring s (1+ open) (1- k))))))
                  (let ((start (sklatex--fraction-scan-atom-backward s k)))
                    (when start
                      (cons start (substring s start k))))))
           (den (if (eq right-char ?\()
                    (let ((close (sklatex--fraction-match-paren-forward s (1+ k))))
                      (when close
                        (cons close
                              (string-trim (substring s (+ k 2) (1- close))))))
                  (let ((end (sklatex--fraction-scan-atom-forward s (1+ k))))
                    (when end
                      (cons end (substring s (1+ k) end)))))))
      (when (and num den
                 (not (string-empty-p (cdr num)))
                 (not (string-empty-p (cdr den))))
        (list (car num) (car den) (cdr num) (cdr den))))))

(defun sklatex--fraction-convert-region (beg end)
  "Convert fraction in region BEG..END to `\\frac{num}{den}'."
  (let* ((raw (buffer-substring-no-properties beg end))
         (left-ws (- (length raw) (length (string-trim-left raw))))
         (right-ws (- (length raw) (length (string-trim-right raw))))
         (trimmed (string-trim raw))
         (slashes (sklatex--fraction-top-level-slashes trimmed)))
    (unless (= (length slashes) 1)
      (user-error "Region must contain exactly one top-level /"))
    (let* ((k (car slashes))
           (left (string-trim (substring trimmed 0 k)))
           (right (string-trim (substring trimmed (1+ k)))))
      (when (or (string-empty-p left) (string-empty-p right))
        (user-error "Fraction numerator and denominator must be non-empty"))
      (let* ((num (sklatex--fraction-strip-outer-parens left))
             (den (sklatex--fraction-strip-outer-parens right))
             (replacement (format "\\frac{%s}{%s}" num den))
             (inner-beg (+ beg left-ws))
             (inner-end (- end right-ws)))
        (goto-char inner-beg)
        (delete-region inner-beg inner-end)
        (insert replacement)
        (goto-char (+ inner-beg (length replacement)))))))

(defun sklatex--fraction-convert-at-point ()
  "Convert minimal fraction around point to `\\frac{num}{den}'."
  (let* ((bol (line-beginning-position))
         (eol (line-end-position))
         (s (buffer-substring-no-properties bol eol))
         (pt (- (point) bol))
         (slashes (sklatex--fraction-top-level-slashes s))
         (match nil))
    (dolist (k slashes)
      (let ((parsed (sklatex--fraction-parse-point-mode s k)))
        (when (and parsed
                   (<= (nth 0 parsed) pt)
                   (<= pt (nth 1 parsed)))
          (unless match (setq match (cons k parsed))))))
    (unless match
      (user-error "No fraction at point"))
    (let* ((parsed (cdr match))
           (start (+ bol (nth 0 parsed)))
           (end (+ bol (nth 1 parsed)))
           (num (nth 2 parsed))
           (den (nth 3 parsed))
           (replacement (format "\\frac{%s}{%s}" num den)))
      (goto-char start)
      (delete-region start end)
      (insert replacement)
      (goto-char (+ start (length replacement))))))

;;;###autoload
(defun sklatex-convert-fraction ()
  "Convert a fraction to LaTeX \\frac{NUM}{DEN} syntax.

With an active region, the region must contain exactly one top-level
`/'; the whole left and right sides become numerator and denominator.
This supports multi-token expressions such as derivatives:
  d x / d t                      -> \\frac{d x}{d t}
  \\partial x / \\partial t        -> \\frac{\\partial x}{\\partial t}

Without a region, convert the minimal fraction factor around point:
  (a (b+e))/c                    -> \\frac{a (b+e)}{c}
  a (b+e)/c+d                    -> a \\frac{b+e}{c}+d
  a^2/b_i                        -> \\frac{a^2}{b_i}
  e_{kin}/s_{ij}                 -> \\frac{e_{kin}}{s_{ij}}

Outer parens of a parenthesized numerator/denominator are removed."
  (interactive)
  (atomic-change-group
    (if (use-region-p)
        (let ((beg (region-beginning))
              (end (region-end)))
          (sklatex--fraction-convert-region beg end)
          (deactivate-mark))
      (sklatex--fraction-convert-at-point))))

; * keybinds
(defun sklatex-remove-effect-at-point ()
  "depending on the previous character, remove effects added by sklatex"
  (interactive)
  (save-excursion
    (re-search-backward "[&_^]\\|\\\\\\\\" (sklatex--backwards-search-limit))
    (cond
     ((looking-at-p "&") (sklatex--delete-alignment-operators))
     ((looking-at-p "[_^]") (sklatex--delete-supersubscript))
     ((looking-at-p "\\\\\\\\") (sklatex--linebreak-delete)))))

; * package
(provide 'sklatex)

;;; sklatex.el ends here
