(define-module (day03)
  #:use-module (common-utils)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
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


(define (count-rectangles grid total)
  (if (null? grid)
      total
      (match-let (((x . y) (car grid))
		  (other (cdr grid))
		  (rectangles 0))
	(let ((x-matches (filter (λ (el) (= (car el) x)) other))
	      (y-matches (filter (λ (el) (= (cdr el) y)) other)))
	  (for-each
	   (λ (x-match)
	     (for-each (λ (y-match)
			 (if (member (cons (car y-match) (cdr x-match)) other)
			     (set! rectangles (1+ rectangles))))
		       y-matches))
	   x-matches)
	  (count-rectangles other (+ total rectangles))))))
