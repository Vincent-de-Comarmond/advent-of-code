(define-module (day04)
  #:use-module (common-utils)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1) 
  #:export (part1
	    part2)
)


(define +file-path+
  (get-input-filepath "day04.txt"))

(define (lines-1 file-path)
  (call-with-input-file file-path
    (λ (port) (map string->list 
		   (string-split (string-trim-both (get-string-all port) #\newline)
				 #\newline)))))


(define (partition-line line instruction-length)
  (let ((indexes (iota (length line)))
	(known-map (make-hash-table)))
    (for-each (λ (idx c)
		(if (not (char=? #\? c))
		    (let* ((key (modulo idx instruction-length))
			   (values (hash-ref known-map key '())))
		      (hash-set! known-map key (lset-adjoin char=? values c)))))
	      indexes
	      line)
    known-map))


(define (solve-line line instruction-length)
  (let* ((table (partition-line line instruction-length))
	 (contradictions (hash-map->list (λ (k v) (length v)) table)))
    (if (< (apply max contradictions) 2)
	instruction-length
	(solve-line line (1+ instruction-length)))))


(define (solve line)
  (let* ((known-chars (delete-duplicates
		       (remove (λ (c) (char=? c #\?)) line)))
	 (num-known-chars (length known-chars)))
    (if (< num-known-chars 2)
	1
	(solve-line line num-known-chars))))


(define (part1)
  (apply + (map solve (lines-1 +file-path+))))
;;  8073 is the right answer for part 1


(define (lines-2 file-path)
  (call-with-input-file file-path
    (λ (port) (string->list  (string-delete #\newline (get-string-all port))))))


(define (part2)
  (solve (lines-2 +file-path+)))
;; 1861 is the right answer for part 2
