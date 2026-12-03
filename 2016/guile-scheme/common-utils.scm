(define-module (common-utils)
  #:use-module (ice-9 ftw)
  #:use-module (srfi srfi-1)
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
  (let ((C '())
	(d '())
	(indexes (iota (length A)))
	(highest (list-ref (list-ref A best-idx) target-idx)))
    (map (λ (i x)
	   (let* ((leader (list-ref (list-ref A i) target-idx))
		  (row-mapper (λ (idx row)
				))

		  )
	    

	    )) 
	 indexes
	 A)


    ))


(define* (solve-system A b #:optional index 0)
  (if (not (= 1 (list-ref (list-ref A index) index)))
      (let* ((col (map (λ (row) (list-ref row index)) A))
	     (sub (sublist (col (1+ index))))
	     (best-idx (+ index (list-index sub (apply max sub))))
	     


	     )
	

	)
      


      )
  

  (if (= (list-ref (list-ref A index) index) 0)
      
      


      ))
