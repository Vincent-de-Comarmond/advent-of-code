(define-module (day08)
  #:use-module (common-utils)
  #:use-module (ice-9 match)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:export (part1
	    part2))

(define (get-parameters filepath)
  (let ((raw-input (map (λ (x) (string-split x #\space))
			(string-split (call-with-input-file filepath get-string-all)
				      #\newline))))
    (list (cadr (car raw-input))
	  (string->number (caddr (cadr raw-input)))
	  (string->number (caddr (caddr raw-input))))))


(define +test-input+ (get-parameters (get-input-filepath "day08a.txt")))
(define +full-input+ (get-parameters (get-input-filepath "day08.txt")))


(define (beautiful param-list)
  (match-let (((seed start-pos password-len) param-list))
    (let* ((target seed)
	   (end (+ start-pos password-len))
	   (step 0))
      (substring (last
		  (unfold (λ (seed)
			    (<= end (- (string-length seed)
				       step)))
			  identity
			  (λ (seed)
			    (set! step (1+ step))
			    (string-concatenate (list seed
						      (string-reverse
						       (substring seed (1- step)  (1- (* step 2)))))))
			  target))
		 (1- start-pos)
		 (1- end)))))



(define (part1)
  (beautiful +full-input+))
;; hfdwnrcnqcdwnqhf is the right answer for part1



(define (determine-steps seed char-position)
  ;; We know Sn = a + n*(n-1)/2 = char-position
  ;; This is how fast our "password grows"
  ;; So ... we can work out steps (n) as 
  ;; n^2 -n + 2a - 2*char-position = 0
  ;; n  = (1 + sqrt(1 + 8*char-position - 8*a))/2
  (/ (1+ (sqrt(1 + (* char-position 8) - (* )))))

)


(define (clever-approach seed char-position)
  ;; We know Sn = a + n*(n-1)/2 = char-position
  ;; This is how fast our "password grows"
  ;; So ... we can work out steps (n) as 
  ;; n^2 -n + 2a - 2*char-position = 0
  ;; n  = (1 + sqrt(1 + 8*char-position - 8*a))/2
  

  )















