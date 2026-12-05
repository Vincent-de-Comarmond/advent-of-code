(define-module (day03)
  #:use-module (common-utils)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:export (part1
	    part2))


(define +file-path+
  (get-input-filepath "day03.txt"))


(define* (count-appearences port #:optional (grid '()) (x 0) (y 0))
  (let ((char (read-char port)))
    (case char
      ((#\newline) (count-appearences port grid 0 (1+ y)))
      ((#\.) (count-appearences port grid (1+ x) y))
      ((#\#) (count-appearences port (cons (cons x y) grid) (1+ x) y))
      (else (reverse grid)))))


(define (count-squares grid total)
  (if (null? grid)
      total
      (match-let (((x . y) (car grid))
		  (other (cdr grid))
		  (squares 0))
	(let ((x-matches (filter (λ (el) (= (car el) x)) other))
	      (y-matches (filter (λ (el) (= (cdr el) y)) other)))
	  (for-each
	   (λ (x-match)
	     (let* ((dist (- (cdr x-match) y))
		    (ypoint (cons (+ x  dist) y))
		    (corner (cons (car ypoint) (cdr x-match))))
	       (if (and (member ypoint other) (member corner other))
		   (set! squares (1+ squares)))))
	   x-matches)
	  (count-squares other (+ total squares))))))


(define (part1)
  (let ((grid (call-with-input-file +file-path+ count-appearences)))
    (count-squares grid 0)))
;; 277 is the correct answer for part 1


(define (count-angled-squares grid total)
  (if (null? grid)
      total
      ;; We are going to look only at the "peak"
      ;; So we partition around x and filter to greater y and work with those
      (match-let* (((x . y) (car grid))
		   (other (cdr grid))
		   (geq-y (filter (λ (el) (<= y (cdr el))) other))
		   (squares 0))
	(let-values (((geq-x lt-x) (partition (λ (el) (<= x (car el))) geq-y)))
	  (for-each (λ (candidate) 
		      (match-let* (((x1 . y1) candidate)
				   (dx (- x1 x))
				   (dy (- y1 y))
				   (rest (cdr other))
				   (lower-1 (cons (- x dy) (+ y dx)))
				   (lower-2 (cons (- x1 dy) (+ y1 dx))))
			(if (and (member lower-1 rest) (member lower-2 rest))
			    (set! squares (1+ squares)))))
		    geq-x))
	(count-angled-squares other (+ total squares)))))

(define (part2)
  (let ((grid (call-with-input-file +file-path+ count-appearences)))
    (count-angled-squares grid 0)))
;; 1103 is the correct answer for part 2
