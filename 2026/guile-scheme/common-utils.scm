(define-module (common-utils)
  #:use-module (ice-9 hash-table)
  #:export (get-input-filepath
	    +input-dir+
	    +sep+
	    cache
	    divisors
	    table-size
	    print-table))


(define +sep+ file-name-separator-string)


(define +input-dir+ (string-append (dirname 
				    (dirname (current-filename)))
				   +sep+
				   "inputs"))

(define (get-input-filepath filename)
  (string-append +input-dir+ +sep+ filename))


(define (divisors-raw number)
  (if (= 1 number) '(1)
      (let ((results (list 1 number)))
	(let loop ((i 2))
	  (when (< i (sqrt number))
	    (when (= 0 (remainder number i))
	      (set! results
		    (cons (/ number i) (cons i results))))
	    (loop (1+ i))))
	(sort results <))))


(define (cache func)
  (let ((memory (make-hash-table)))
    (λ args
      (let ((cached (hash-get-handle memory args))) 
	(if cached
	    (cdr cached)
	    (let ((result (apply func args)))
	      (hash-set! memory args result)
	      result))))))


(define divisors (cache divisors-raw))


(define (table-size table)
  (hash-count (const #t) table))


(define (print-table table)
  (hash-for-each (λ (k v) (format #t "~a -> ~a~%" k v)) table))
