(define-module (common-utils)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 textual-ports)
  #:export (get-input-filepath
	    cons+
	    +input-dir+
	    +sep+
	    cache
	    divisors
	    hash-copy
	    port->lines
	    print-char-array
	    print-table
	    table-size))


(define +sep+ file-name-separator-string)


(define +input-dir+ (string-append (dirname 
				    (dirname (current-filename)))
				   +sep+
				   "inputs"))

(define (cons+ a b)
  (cons (+ (car a) (car b)) (+ (cdr a) (cdr b))))


(define (get-input-filepath filename)
  (string-append +input-dir+ +sep+ filename))


(define (port->lines port)
  (string-split (string-trim-both (get-string-all port)
				  #\newline)
		#\newline))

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

(define (hash-copy table)
  (let ((copy (make-hash-table)))
    (hash-for-each (λ (k v) (hash-set! copy k v)) table)
    copy))


(define (print-char-array grid)
  (format #t "~a~%" 
	  (string-join (map list->string (array->list grid)) "\n")))



