(define-module (day06_1)
  #:use-module (common-utils)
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


(define (walk table remove-us steps)
  (if (< (table-size table) 2)
      (values (car (hash-map->list (λ (k v) k) table)) steps)
      (let ((next-gen (delete-duplicates
		       (append-map (λ (x) (hash-ref table x '())) remove-us))))
	(for-each (λ (k) (hash-remove! table k)) remove-us)
	(walk table next-gen (1+ steps)))))


(define (find-corners grid)
  (hash-fold (λ (key value previous)
	       (if (= (length value) 2) (cons key previous) previous))
	     '()
	     grid))


(define (part1)
  (let ((starting-points (find-corners +full-grid+)))
    (walk (hash-copy +full-grid+) starting-points 0)))
;; 1461 is the solution for part1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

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







;; (define (generate-rectangle x y distance)
;;   (let loop ((i (- x distance))
;; 	     (points '()))
;;     (if (= i (+ x distance))
;; 	(delete-duplicates (cons (cons i y) points))
;; 	(let* ((dj (- distance (abs (- x i))))
;; 	       (p1 (cons i (+ y dj)))
;; 	       (p2 (cons i (- y dj))))
;; 	  (loop (1+ i) (cons p2 (cons p1 points)))))))


;; (define (get-intersections grid target-idx x1 y1 x2 y2 x3 y3)
;;   (let ((d1 (distance grid 1 target-idx))
;; 	(d2 (distance grid 2 target-idx))
;; 	(d3 (distance grid 3 target-idx)))

;;     (let ((r1 (generate-rectangle x1 y1 d1))
;; 	  (r2 (generate-rectangle x2 y2 d2))
;; 	  (r3 (generate-rectangle x3 y3 d3)))
;;       (lset-intersection equal? r1 r2 r3))))


;; (define (test-solve)
;;   (let ((soln (apply get-intersections (cons +test-grid+ +test-points+))))
;;     (if (not (= (length soln) 1))
;; 	(begin 
;; 	  (format #t "Non unique solution found: ~a~%" soln)
;; 	  (error "Non-unique solution found"))
;; 	(format #f "~d,~d" (car (car soln)) (cdr (car soln))))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Results in non-unique solution - probably many points outside of grid ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (define (full-solve)
;;   (let ((soln (apply get-intersections (cons +full-grid+ +full-points+))))
;;     (if (not (= (length soln) 1))
;; 	(begin 
;; 	  (format #t "Non unique solution found: ~a~%" soln)
;; 	  (error "Non-unique solution found"))
;; 	(format #f "~d,~d" (car (car soln)) (cdr (car soln))))))





  ;; (let ((soln (apply get-intersections (cons +full-grid+ +full-points+))))
  ;;   (if (not (= (length soln) 1))
  ;; 	(begin 
  ;; 	  (format #t "Non unique solution found: ~a~%" soln)
  ;; 	  (error "Non-unique solution found"))
  ;; 	(format #f "~d,~d" (car (car soln)) (cdr (car soln))))))


(define +test-points+ '(7 11 20 10 22 12 20))
(define +full-points+ '(2026 47 30 29 59 56 35))


(define (index-distance table start stop)
  (let ((copy (hash-copy table)))
    (letrec ((inner (λ (tab remove-us steps)
		      (if (member stop remove-us)
			  steps
			  (let ((next-gen
				 (delete-duplicates
				  (append-map (λ (x) (hash-ref tab x '())) remove-us))))
			    (for-each (λ (k) (hash-remove! tab k)) remove-us)
			    (inner tab next-gen (1+ steps)))))))
      (inner copy (list start) 0))))


(define (real-distance point1 point2)
  (apply + (map abs (map - point1 point2))))
