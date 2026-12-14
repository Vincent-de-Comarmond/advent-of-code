(define-module (day06)
  #:use-module (common-utils)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:export (part1
	    part2))


(define (hash-push! table key val)
  (hash-set! table
	     key
	     (cons val (hash-ref table key '()))))

(define (get-input filepath)
  (let ((table (make-hash-table))
	(lines (call-with-input-file filepath  port->lines)))
    (for-each (λ (line)
		(let ((numbers
		       (map string->number (string-split line
							 (λ (c) (member c '(#\, #\-)))))))
		  (for-each (λ (num)
			      (hash-push! table (car numbers) num)
			      (hash-push! table num (car numbers)))
			    (cdr numbers))))
	      lines)
    table))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define +test-grid+ (get-input (get-input-filepath "day06a.txt")))
(define +full-grid+ (get-input (get-input-filepath "day06.txt")))


(define (walk table remove-us)
  (let ((copy (hash-copy table)))
    (define (inner seen steps)
      (if (< (table-size copy) 2)
	  (values (car (hash-map->list (λ (k v) k) copy)) steps)
	  (let ((next-gen (delete-duplicates
			   (append-map (λ (x) (hash-ref copy x '())) seen))))
	    (for-each (λ (k) (hash-remove! copy k)) seen)
	    (inner next-gen (1+ steps)))))
    (inner remove-us 0)))


(define (find-corners grid)
  (hash-fold (λ (key value previous)
	       (if (= (length value) 2) (cons key previous) previous))
	     '()
	     grid))


(define (part1)
  (let ((starting-points (find-corners +full-grid+)))
    (walk (hash-copy +full-grid+) starting-points)))
;; 1461 is the solution for part1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define (idx-distance table start end)
  (let ((copy (hash-copy table)))
    (define (inner seen steps)
      (if (member end seen)
	  steps
	  (let ((next-gen
		 (delete-duplicates (append-map
				     (λ (x) (hash-ref copy x '()))
				     seen))))
	    (for-each (λ (k) (hash-remove! copy k)) seen)
	    (inner next-gen (1+ steps)))))
    (inner (list start) 0)))


(define (idx-diamond table start distance)
  (let ((copy (hash-copy table)))
    (define (inner seen steps)
      (if (= distance steps)
	  seen
	  (let ((next-gen
		 (delete-duplicates (append-map
				     (λ (x) (hash-ref copy x '()))
				     seen))))
	    (for-each (λ (k) (hash-remove! copy k)) seen)
	    (inner next-gen (1+ steps)))))
    (inner (list start) 0)))



(define (make-diamond table start distance)
  (let ((getter (λ (k) (hash-ref table k '()))))
    (letrec ((inner (λ (current steps seen)
		      (if (<= steps 0)
			  current
			  (let* ((next-all (append-map getter current))
				 (next-trim (delete-duplicates next-all))
				 (next-gen (filter (λ (el)
						     (not (member el seen)))
						   next-trim)))
			    (inner next-gen
				   (1- steps)
				   (append current seen)))))))
      (inner (list start) distance '()))))


(define (distance-diamond point distance)
  (match-let (((x0 y0) point))
    (let ((start (list (- x0 distance) y0)))

      (define (inner seen)
	(match-let (((x y) (car seen)))
	  (if (= x (+ x0 distance))
	      (delete-duplicates seen equal?)
	      (let* ((next-x (1+ x))
		     (dx (abs (- x0 next-x)))
		     (dy (- distance dx))
		     (up (list next-x (+ y0 dy)))
		     (down (list next-x (- y0 dy))))
		(inner (cons up (cons down seen)))))))
      (inner (list start)))))



(define (triangulate-distance table target-idx point1 point2 point3)
  (let ((d1 (idx-distance table 1 target-idx))
	(d2 (idx-distance table 2 target-idx))
	(d3 (idx-distance table 3 target-idx)))
    
    (let ((r1 (distance-diamond point1 d1))
	  (r2 (distance-diamond point2 d2))
	  (r3 (distance-diamond point3 d3)))
      (lset-intersection equal? r1 r2 r3))))


(define* (triangulate-idx-check table target-idx #:optional (idx1 1) (idx2 2) (idx3 3))
  (let ((d1 (idx-distance table idx1 target-idx))
	(d2 (idx-distance table idx2 target-idx))
	(d3 (idx-distance table idx3 target-idx)))
    
    (let ((r1 (make-diamond table idx1 d1))
	  (r2 (make-diamond table idx2 d2))
	  (r3 (make-diamond table idx3 d3)))
      (lset-intersection equal? r1 r2 r3))))


(define +test-points+ '(7 (11 20) (10 22) (12 20)))
(define +full-points+ '(2026 (47 30) (29 59) (56 35)))


(define (real-distance point1 point2)
  (apply + (map abs (map - point1 point2))))
