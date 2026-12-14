(define-module (day10)
  #:use-module (common-utils)
  #:use-module (ice-9 arrays)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:export (part1 part2))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (define (process-input-grids filepath)									      ;;
;;   (let ((raw-string (call-with-input-file filepath get-string-all)))					      ;;
;;     (let ((lines (string-split raw-string #\newline)))							      ;;
;;       (letrec ((splitter (λ (input-lines accum1 accum2)							      ;;
;; 			   (if (null? input-lines)								      ;;
;; 			       accum2										      ;;
;; 			       (if (= (string-length (car input-lines)) 0)					      ;;
;; 				   (splitter (cdr input-lines) '() (cons accum1 accum2))			      ;;
;; 				   (splitter (cdr input-lines) (cons (car input-lines) accum1) accum2))))))	      ;;
;; 	(map													      ;;
;; 	 (λ (g) (list->array 2											      ;;
;; 			     (map string->list (reverse g))))							      ;;
;; 	 (splitter lines '() '()))))))										      ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


(define (port->hash-tables port accum table i j previous)
  (let ((char (read-char port))
	(setter! (λ (x y v)
		   (if (not (char=? v #\#))
		    (hash-set! table (list x y) v))
		   table)))
    (cond  ((eof-object? char)
	    (reverse (cons table accum)))
	   ((char=? char previous #\newline)
	    (port->hash-tables port
			       (cons table accum)
			       (make-hash-table)
			       0
			       0
			       char))
	   ((char=? char #\newline)
	    (port->hash-tables port accum
			       table
			       (1+ i)
			       0
			       char))
	   (else
	    (port->hash-tables port
			       accum
			       (setter! i j char)
			       i
			       (1+ j)
			       char)))))



(define (process-input-tables filepath)
  (call-with-input-file
      filepath
    (λ (port)
      (port->hash-tables port '() (make-hash-table) 0 0 #\newline))))


(define +test-maps+ (process-input-tables (get-input-filepath "day10a.txt")))
(define +full-maps+ (process-input-tables (get-input-filepath "day10.txt")))


(define (find-targets table target)
  (hash-fold (λ (k v acc)
	       (if (equal? v target)
		   (cons k acc)
		   acc))
	     '()
	     table))


(define (solve-bfs table current seen target step)
  (let* ((naive-possabilities (append-map
			       (λ (point)
				 (list (map + point '(0 -1))
				       (map + point '(1 0))
				       (map + point '(0 1))
				       (map + point '(-1 0))))
			       current))
	 (naive-values (map (λ (point) (hash-ref table point))
			    naive-possabilities)))
    (if (member target naive-values)
	(1+ step)
	(let ((filtered-next (filter-map (λ (point value)
					   (and value point))
					 naive-possabilities
					 naive-values)))
	  (solve-bfs table
		     (filter (λ (x) (not (member x seen))) filtered-next)
		     (append current seen)
		     target
		     (1+ step))))))

(define (part1)
  (apply *
	 (map (λ (hash-map)
		(apply + (map (λ (start)
				(solve-bfs hash-map
					   (list start)
					   '()
					   #\S
					   0))
			      (find-targets hash-map #\@))))
	      +full-maps+)))
;; 27845836800 is the right answer for part 1


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define (naive-broadcast-step robot-position-sets)
  (let ((up-right-down-left '((-1 0) (0 1) (1 0) (0 -1))))
    (append-map (λ (position-set)
		  (map (λ (robot)
			 (map (λ (delta)
				(map + delta robot))
			      up-right-down-left))
		       position-set))
		robot-position-sets)))


(define (broadcast-step table robot-positions)
  (let ((naive-steps (naive-broadcast-step robot-positions)))
    (map (λ (proposed)
	   (map (λ (base new)
		  (if (hash-ref table new)
		      new
		      base))
		proposed
		robot-positions))
	 naive-steps)))


(define (get-all table positions)
  (map (λ (point) (hash-ref table point)) positions))


(define (test-all table positions target)
  (every (λ (x)
	   (and x (char=? x target)))
	 (get-all table positions)))


(define (solve-simultaneous table current seen step)
  (let ((unseen (filter
		 (λ (element) (not (member element seen)))
		 current)))
    (format #t "Length unseen:~a~%" (length unseen))
    (format #t "Length seen:~a~%" (length seen))
    (format #t "Step: ~a~%" step)

    (if (any (λ (simultaneous-position)
	       (test-all table
			 simultaneous-position
			 #\S))
	     unseen)
	step
	(solve-simultaneous table
			    (broadcast-step table unseen)
			    (append unseen seen)
			    (1+ step)))))
