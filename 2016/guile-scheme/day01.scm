(define-module (day01)
  #:use-module (common-utils)
  #:use-module (ice-9 textual-ports)
  #:export (part1
	    part2))


(define +input+
  (call-with-input-file
      (get-input-filepath "day01.txt")
    (λ (port)
      (map string-trim-both (string-split (get-string-all port)
					  #\,)))))


(define (walk directions loc dir)
  (if (null? directions)
      loc
      (let* ((instruction (car directions))
	     (turn (if (char=? #\R (string-ref instruction 0))
		       0+1i
		       0-1i))
	     (new-dir (* dir turn))
	     (steps (string->number (substring instruction 1))))
	(walk (cdr directions) (+ loc (* new-dir steps)) new-dir))))


(define (part1)
  (let ((endpoint (walk +input+ 0+0i 0+1i)))
    (+ (abs (real-part endpoint))
       (abs (imag-part endpoint)))))
;; 226 is the correct answer for part 1


(define (check-intersection s0 e0 start-list delta-list end-list)
  (let ((d0 (- e0 s0))
	(d1 (car delta-list))
	(s1 (car start-list))
	(e1 (car end-list)))
    (if (and (not (= 0 (imag-part (* d0 d1))))
	     
	 )
	


	)


    ))


(define (walk-visited directions loc dir visited)
  (let* ((instruction (car directions))
	 (turn (if (char=? #\R (string-ref instruction 0))
		   0+1i
		   0-1i))
	 (steps (string->number (substring instruction 1)))
	 (new-dir (* dir turn))
	 (new-loc (+ loc (* new-dir steps))))
    (if (member new-loc visited)
	new-loc
	(walk-visited (cdr directions) new-loc new-dir (cons new-loc visited)))))


(define (part2)
  (let ((endpoint (walk-visited +input+ 0+0i 0+1i '())))
    (+ (abs (real-part endpoint))
       (abs (imag-part endpoint)))))
;; 240 is too large for part 2
