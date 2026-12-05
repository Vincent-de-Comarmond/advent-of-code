(define-module (day04)
  #:use-module (common-utils)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  ;; #:export (part1 part2)
)


(define +file-path+
  (get-input-filepath "day04a.txt"))


(define +input+
  (call-with-input-file +file-path+
    (λ (port) (map string->list 
		   (string-split (get-string-all port)
				 #\newline)))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; We are looking for a pattern that unknown_pos + n * length = known ;;
;; for each letter						      ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define (filter-char to-remove input-lst)
  (filter (λ (x) (char=? to-remove x)) input-lst))


(define (propose-candidates position instruction-length total-length)
  (filter (λ (x) (<= x total-length))
	  (iota (ceiling-quotient total-length instruction-length)
		position
		instruction-length)))


(define (solve-single known-positions minimum-length maximum-length)
  

  )


(define (solve known-map
	       options
	       candidates
	       instruction-length
	       total-length)
  (cond
   ((= 0 (length options))
    (solve known-map
	   (hash-map->list (λ (k v) k) known-map)
	   candidates
	   instruction-length
	   total-length))
   ((= 0 (length candidates))
    (solve known-map
	   options
	   (map (λ (x) (list x)) options)
	   instruction-length
	   total-length))
   (else (let ((next-gen '()))
	   

	   ))
   
  ))







(define (solve-line line)
  (format #t "Line: ~a~%" line)
  (cond 
   ((not (member #\? line)) 0)
   ((= 1 (length (delete-duplicates line))) 1)
   ((= 2 (length (delete-duplicates line))) 1)
   (else (let ((known-locs (make-hash-table)))
	   (for-each (λ (idx char)
		       (if (not (char=? char #\?)) 
			   (hash-set! known-locs
				      char
				      (cons idx (hash-ref known-locs char '())))))
		     (iota (length line) 1)
		     line)
	   (hash-for-each (λ (k v) (format #t "~a -> ~a~%" k v)) known-locs)
	   ))
   ))



(define (part1)
  (map (λ (line) (solve-line line)) +input+))
