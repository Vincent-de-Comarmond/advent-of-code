(define-module (common-utils)
  #:use-module (ice-9 ftw)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:export (get-input-filepath
	    +input-dir+
	    +sep+))


(define +sep+ file-name-separator-string)


(define +input-dir+ (string-append (dirname 
				    (dirname (current-filename)))
				   +sep+
				   "inputs"))

(define (get-input-filepath filename)
  (string-append +input-dir+ +sep+ filename))


(define (conjugate complex-number)
  (make-rectangular (real-part complex-number) (- (imag-part complex-number))))


(define (transpose M)
  (apply map list M))


(define (dot v1 v2)
  (apply + (map * v1 v2)))


(define (mmult A B)
  (let ((T (transpose B)))
    (map 
     (λ (col) (map (λ (row) (dot row col)) A))
     T)))


(define (sublist lst start end)
  (list-head (list-tail lst start) (- end start)))



(define (rescale A b target-idx best-idx)
  (let* ((C '())
	 (d '())
	 (indexes (iota (length A)))
	 (best-row (list-ref A best-idx))
	 (best-val (list-ref b best-idx))
	 (highest (list-ref best-row target-idx)))
    (map (λ (idx row val)
	   (let* ((leader (list-ref row target-idx))
		  (new-row (if (= idx best-idx)
			       (map (λ (x) (/ x highest)) row)
			       (map (λ (x y) (- x (* y (/ leader highest)))) row best-row)))
		  (new-val (if (= idx best-idx)
			       (/ val best-val)
			       (- val (* val best-val)))))
	     (set! C (cons new-row C))
	     (set! d (cons new-val d))
	     (format #t "~a ~a ~%" C d)

	     ))
	   indexes
	   A
	   b)
    (values (reverse C) (reverse d))))


(define* (solve-system A b #:optional (index 0))
  (if (not (= 1 (list-ref (list-ref A index) index)))
      (let* ((col (map (λ (row) (list-ref row index)) A))
	     (sub (sublist col (1+ index) (length col)))
	     (best-idx (+ index (list-index sub (apply max sub)))))
	(let-values (((C d) (rescale A b index best-idx)))
	  (solve-system C d (1+ index))))
      (if (<= (length b) index)
	  (values A b)
	  (solve-system A b (1+ index)))))
