(define-module (day09)
  #:use-module (common-utils)
  #:use-module (ice-9 arrays)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:export (part1 part2))


(define (process-input filepath)
  (let ((position-grid (map string->list (call-with-input-file filepath port->lines))))
    (list->array 2 position-grid)))


(define +costs+
  (alist->hash-table '((#\| . 2)
		       (#\- . 3)
		       (#\F . 5)
		       (#\7 . 7)
		       (#\L . 11)
		       (#\J . 13))))

(define +block-up+ '(#\# #\- #\L #\J))
(define +block-down+ '(#\# #\- #\F #\7))
(define +block-left+ '(#\# #\| #\7 #\J))
(define +block-right+ '(#\# #\| #\F #\L))

(define +allow-up+ '(#\| #\7 #\F))
(define +allow-down+ '(#\| #\J #\L))
(define +allow-left+ '(#\- #\F #\L))
(define +allow-right+ '(#\- #\J #\7))

(define (propose-tile top right down left)
  (cond 
   ((and (member top +block-up+) (member right +block-right+)) #\7)
   ((and (member top +block-up+) (member down +block-down+)) #\-)
   ((and (member top +block-up+) (member left +block-left+)) #\F)
   ((and (member right +block-right+) (member down +block-down+)) #\J)
   ((and (member right +block-right+) (member left +block-left+)) #\|)
   ((and (member down +block-down+) (member left +block-left+)) #\L)
   
   ((and (member top +allow-up+) (member right +allow-right+)) #\L)
   ((and (member top +allow-up+) (member down +allow-down+)) #\|)
   ((and (member top +allow-up+) (member left +allow-left+)) #\J)
   ((and (member right +allow-right+) (member down +allow-down+)) #\F)
   ((and (member right +allow-right+) (member left +allow-left+)) #\-)
   ((and (member down +allow-down+) (member left +allow-left+)) #\7)
   (else #f)))


(define +test-input+ (process-input (get-input-filepath "day09a.txt")))
(define +full-input+ (process-input (get-input-filepath "day09.txt")))


(define (make-idxs accessor row-dims col-dims)
  (let ((dummy (make-array #f row-dims col-dims)))
    (array-index-map! dummy (λ (i j) (accessor (cons i j))))
    dummy))


(define +neighbour-points+
  (map (λ (di)
	 (map (λ (dj) (cons di  dj)) '(-1 1)))
       '(-1 1)))


(define (infer-step grid)
  (let ((changed #f)
	(dims (array-dimensions grid))
	(grid-get (λ (i j) (if (array-in-bounds? grid i j)
			       (array-ref grid i j)
			       #\#)))
	(grid-set! (λ (i j v) (if (array-in-bounds? grid i j)
				  (array-set! grid v i j)))))
    (array-for-each (λ (i j v)
		      (if (char=? v #\.)
			  (let* ((top (grid-get (1- i) j))
				 (right (grid-get i (1+ j)))
				 (bottom (grid-get (1+ i) j))
				 (left (grid-get i (1- j)))
				 (proposed (propose-tile top right bottom left)))
			    (when proposed
			      (set! changed #t)
			      (grid-set! i j proposed)))))
		    (apply make-idxs car dims)
		    (apply make-idxs cdr dims)
		    grid)
    (if (not changed)
	grid
	(infer-step grid))))



(define (score grid)
  (let ((dims (array-dimensions grid))
	(grid-get (λ (i j) (if (array-in-bounds? grid i j)
			       (array-ref grid i j)
			       #\#)))
	(total 0))
    (array-for-each (λ (i j v)
		      (if (not (member v '(#\# #\.)))
			  (let ((base-cost (hash-ref +costs+ v))
				(position-factor (+ 1 i (* j 1000))))
			    (when base-cost
			      (set! total (+ total (* base-cost position-factor)))))))
		    (apply make-idxs car dims)
		    (apply make-idxs cdr dims)
		    grid)
    total))


(define (part1)
  (let ((copy (array-copy +full-input+)))
    (infer-step copy)
    (score copy)))
;; 7215445257 is too low for part 1
;; 8033657479 is the correct answer for part 1 ... depressing typo mistake
