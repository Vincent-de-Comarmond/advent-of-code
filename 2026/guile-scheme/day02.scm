(define-module (day02)
  #:use-module (common-utils)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:export (part1
	    part2))

(define +file-path+
  (get-input-filepath "day02.txt"))


(define +waypoint-list+
  (string->list "roygbv"))


(define (position current)
  (list-index (λ (x) (char=? x current)) +waypoint-list+))


(define (distance current next)
  (modulo (- (position next) (position current)) 6))


(define* (solve-1 port #:optional (current #\r) (travelled 0))
  (let ((c (read-char port)))
    (if (char=? c #\newline)
	travelled
	(let ((naive (distance current c)))
	  (solve-1 port c (+ travelled (if (= naive 0) 6 naive)))))))


(define (part1)
  (call-with-input-file +file-path+ solve-1))
;; 3527 is the right answer


(define (step current step-size)
  (list-ref +waypoint-list+
	    (modulo (+ (position current) step-size) 6)))


(define (count-appearences port)
  (let ((ht (make-hash-table))
	(chars ((compose string->list string-trim-right get-string-all) port)))
    (for-each 
     (λ (c) (hash-set! ht c (1+ (hash-ref ht c 0))))
     chars)
    ht))


(define (furthest table current max-dist)
  (let ((proposed (step current max-dist)))
    (if (hash-ref table proposed)
	(cons proposed max-dist)
	(furthest table current (1- max-dist)))))


(define* (solve-2 table #:optional (current-loc #\r) (current-dist 0))
  (if (= 0 (hash-count (const #t) table))
      current-dist
      (match-let (((next . delta) (furthest table current-loc 6)))
	(let ((new-dist (+ delta current-dist (* 6 (1- (hash-ref table next))))))
	  (hash-remove! table next)
	  (solve-2 table next new-dist)))))


(define (part2)
  (let ((ht (call-with-input-file +file-path+ count-appearences)))
    (solve-2 ht #\r 0)))
;; 5851 is the correct answer for part 2
