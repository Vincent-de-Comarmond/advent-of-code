(define-module (day05)
  #:use-module (common-utils)
  #:use-module (ice-9 regex)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:export (part1
	    part2))


(define (digit->char n)
  (integer->char (+ n (char->integer #\0))))


(define (make-function input-string)
  (let* ((char0 (string-ref input-string 0))
	 (numerics (map string->number
			(map match:substring
			     (list-matches "[0-9]+" input-string))))
	 (num (if (null? numerics) 0 (car numerics))))
    (λ (in)
      (cond 
       ((string=? input-string "bksp") (euclidean-quotient in 10))
       ((string=? input-string "oct") (string->number (format #f "~o" in)))
       ((char=? char0 #\*) (* in num)) 
       ((char=? char0 #\/) (euclidean-quotient in num))
       ((= (length numerics) 1) (if (= in 0)
				    num
				    (string->number (format #f "~d~d" in num))))
       (else (let* ((c1 (digit->char num))
		    (c2 (digit->char (cadr numerics)))
		    (func (λ (c) (if (char=? c c1) c2 c))))
	       (string->number (string-map func (format #f "~d" in)))))))))


(define +file-path+
  (get-input-filepath "day05.txt"))


(define +input+
  (call-with-input-file +file-path+
    (λ (port) (string-split 
	       (string-delete (λ (c) (member c '(#\[ #\] #\newline)))
			      (get-string-all port))
	       #\space))))


(define +functions+
  (map make-function +input+))


(define (apply-non-cached value)
  (map (λ (f) (f value)) +functions+))


(define apply-all (cache apply-non-cached))


(define (solve-part-1)
  (let* ((press1 (delete-duplicates (append-map apply-all '(0))))
	 (press2 (delete-duplicates (append-map apply-all press1)))
	 (press3 (delete-duplicates (append-map apply-all press2)))
	 (soln (delete-duplicates (append '(0) press1 press2 press3))))
    (apply + soln)))

(define (part1)
  (solve-part-1))
;; 18957 is the right answer for part1


(define (solve-part-2 seen-table start-count)
  (let ((keys (hash-map->list (λ (k v) k) seen-table)))
    (for-each (λ (k) (for-each
		      (λ (v) (if (< v 10000) (hash-set! seen-table v #t)))
		      (apply-all k)))
	      keys)
    (let ((end-count (table-size seen-table)))
      (if (= start-count end-count)
	  (apply + (hash-map->list (λ (k v) k) seen-table))
	  (solve-part-2 seen-table end-count)))))


(define (part2)
  (let ((seen-table (make-hash-table)))
    (hash-set! seen-table 0 #t)
    (solve-part-2 seen-table 1)))
;; 40767683 is the right answer for part 2
