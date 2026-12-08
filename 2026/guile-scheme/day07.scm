(define-module (day07)
  #:use-module (common-utils)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 regex)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:use-module (srfi srfi-13)
  ;; #:use-module (system vm trap-state)
  #:export (part1
	    part2))

(define (get-instructions filepath)
  (call-with-input-file
      filepath
    (λ (port) (string-split (string-trim-both (get-string-all port)
					      #\newline)
			    #\newline))))

(define +test-input+ (get-instructions (get-input-filepath "day07a.txt")))
(define +full-input+ (get-instructions (get-input-filepath "day07.txt")))



(define (extract-numbers input-string)
  (map string->number (map match:substring (list-matches "[-0-9]+" input-string))))


(define (extract-tags input-string)
  (map match:substring (list-matches "[A-Z]+" input-string)))

(define (populate-table table instructions end-condition-func)
  (format #t "Instruction size: ~d~%" (length instructions))
  (format #t "Table size: ~d~%" (hash-count (const #t) table))
  (if (end-condition-func)
      table
      (let ((new-instructions '()))
	(for-each (λ (instruction)

		    (let ((tags (extract-tags instruction))
			  (numbers (extract-numbers instruction))
			  (table-get (λ (k) (hash-ref table k)))
			  (table-set! (λ (k v) (hash-set! table k v))))

		      (let ((negatives (map - numbers))
			    (subject (car tags))
			    (left (if (< 1 (length tags)) (cadr tags)))
			    (right (if (< 2 (length tags)) (caddr tags))))
			;; (format #t "~a~%~a, ~a~%" instruction tags numbers)

			(cond
			 ((= (length tags) 1) (table-set! subject numbers))

			 ((and (= (length tags) 2) (table-get left))
			  (table-set! subject (map + (table-get left) numbers)))

			 ((and (= (length tags) 2) (table-get subject))
			  (table-set! left (map + (table-get subject) negatives)))

			 ((and (= (length tags) 3)
			       (= 2 (apply + (map (λ (t) (if (table-get t) 1 0)) tags))))
			  (cond
			   ((not (table-get subject))
			    (table-set! subject
					(map (λ (x) (/ x 2))
					     (map +
						  (table-get left)
						  (table-get right)))))
			   ((not (table-get left))
			    (table-set! left (map - 
						  (map (λ (x) (* x 2)) (table-get subject))
						  (table-get right))))
			   (else
			    (table-set! right (map - 
						   (map (λ (x) (* x 2)) (table-get subject))
						   (table-get left))))))
			 (else (set! new-instructions (cons instruction new-instructions)))))))
		  instructions)
	(populate-table table new-instructions end-condition-func))))


(define (part1)
  (let ((search-for "SHOVEL")
	(known (make-hash-table)))
    (let ((stop (λ () (hash-ref known search-for))))
      (populate-table known +full-input+ stop)
      (apply format #f "~d,~d" (hash-ref known search-for)))))
;; 16570,19483 is the right answer for part 1


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define (cut-noise instructions new-instructions search seen)
  ;; (format #t "Instructions size: ~d~%" (length new-instructions))
  (let ((unseen (lset-difference string=? search seen)))
    (if (= (length unseen) 0)
	new-instructions
	(begin
	  (for-each (λ (instruction)
		      (for-each (λ (tag)
				  (let ((tags (extract-tags instruction)))
				    (when (member tag tags)
				      (set! new-instructions (cons instruction new-instructions))
				      (set! seen (cons tag seen))
				      (set! search (append search tags)))))
				unseen))
		    instructions)
	  (cut-noise instructions
		     (delete-duplicates new-instructions string=?)
		     (delete-duplicates search string=?)
		     (delete-duplicates seen string=?))))))


;; What we need, unforutnately, is something to symbolically remove
;; things ... like:

;; A = B/2 + C/2
;; B = A/2 + (a, b)
;; C = A/2 + (c, d)
;; 2A = A + (a, b) + (c, d)
;; A = (a+c, b+d)

;; Not currently handled - not sure I cand hand-roll this

(define (part2)
  (let ((known (make-hash-table))
	(search-for "X"))
    (let ((reduced (cut-noise +full-input+ '() (list search-for) '()))
	  (stop (λ () (hash-ref known search-for))))
      (populate-table known +full-input+ stop)
      (apply format #f "~d,~d" (hash-ref known search-for)))))
