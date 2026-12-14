(define-module (day12)
  #:use-module (common-utils)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-13)
  ;; #:export (day1
  ;; 	    day2)
  )

(define (split-on-subsring input-string split-substring)

  (define (inner input-string accum)
    (let ((split-point (string-contains input-string split-substring)))
      (if split-point
	  (inner (substring input-string
			    (+ split-point (string-length split-substring)))
		 (cons (string-trim-both (substring input-string 0 split-point)
					 #\newline)
		       accum))
	  (reverse accum))))

  (inner input-string '()))


(define (string->hash-table input-string)
  (let ((table (make-hash-table))
	(lines (string-split input-string #\newline)))
    (for-each (λ (row line)
		(for-each (λ (col char)
			    (if (not (char=? char #\#))
				(hash-set! table
					   (list row col)
					   char)))
			  (iota (string-length line))
			  (string->list line)))
	      (iota (length lines))
	      lines)
    table))


(define (make-tables lines)
  (let ((recursive-table (make-hash-table))
	(mundane-table (make-hash-table)))

    (define (inner lines label idx)
      (format #t "Label: ~a~%" label)
      ;; (format #t "~a~%" lines)
      (if (null? lines)
	  (values recursive-table mundane-table)
	  (let ((line (car lines))
		(rest (cdr lines)))
	    (format #t "First line: ~a~%" line)
	    (case (modulo idx 3)
	      ((0)
	       (inner rest (substring line 6 7) (1+ idx)))
	      ((1) 
	       (hash-set! recursive-table
			  label
			  (string->hash-table line))
	       (inner rest label (1+ idx)))
	      ((2)
	       (hash-set! mundane-table
			  label
			  (string->hash-table line))
	       (inner rest label (1+ idx)))))))
    (inner lines "" 0)))

(define-values (+test-recursive+ +test-mundane+)
  (make-tables (split-on-subsring
		(call-with-input-file (get-input-filepath "day12a.txt") get-string-all)
		"\n\n")))

;; (define-values (+full-recursive+ +full-mundane+)
;;   (make-tables (split-on-subsring
;; 		(call-with-input-file (get-input-filepath "day12.txt") get-string-all)
;; 		"\n\n")))
