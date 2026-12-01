(define-module (day01)
  #:use-module (common-utils)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 textual-ports)
  #:export (part1
	    part2))


(define (count-appearences port)
  (let ((ht (make-hash-table))
	(lines (string-split (get-string-all port) #\newline)))
    (for-each (λ (line)
		(if (not (string-null? line))
		    (let ((current (hash-ref ht line)))
		      (if current
			  (hash-set! ht line (+ current 1))
			  (hash-set! ht line 1)))))
	      lines)
    (hash-map->list cons ht)))


(define +input+
  (let ((ht (make-hash-table)))
    (call-with-input-file
	(get-input-filepath "day01.txt")
      count-appearences)))

(define (sort-ascending alpha beta)
  (< (cdr alpha) (cdr beta)))

(define (sort-descending alpha beta)
  (> (cdr alpha) (cdr beta)))

(define (part1)
  (let ((most-frequent (list-head (sort +input+ sort-descending) 3)))
    (apply * (map (compose string->number car) most-frequent))))
;; 147517440 is the right answer for part 1


(define (part2)
  (let ((least-frequent (list-head (sort +input+ sort-ascending) 3)))
    (apply * (map (compose string->number car) least-frequent))))
;; 333520242 is the right answer for part 2
