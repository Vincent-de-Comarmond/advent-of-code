(define-module (day11)
  #:use-module (common-utils)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:export (part1
	    part2))


(define +test-input+
  (call-with-input-file
      (get-input-filepath "day11a.txt")
    port->lines))


(define +full-input+
  (call-with-input-file
      (get-input-filepath "day11.txt")
    port->lines))


(define (line->expression line)
  (let ((conditional (cond 
		      ((string-index line #\<) <)
		      ((string-index line #\>) >)
		      (else #f)))
	(numbers (map string->number
		      (map match:substring
			   (list-matches "-?[0-9]+" line))))
	(parts (string-split line #\space)))
    (let ((operator (if (string=? (cadddr parts) "+")
			+
			-)))
      (let ((transform-expr (if (string=? (caddr parts) "acc")
			      (λ (x) (operator x (car numbers)))
			      (λ (x) (operator (car numbers) x)))))
	(if conditional
	    (λ (x) (if (conditional x (cadr numbers))
		       (transform-expr x)
		       x))
	    transform-expr)))))


(define (page->program lines)
  (apply compose (map line->expression (reverse lines))))


(define (part1)
  ((page->program +full-input+) 2026))
;; 114416610143 is the right answer for part1



(define (line->inverse-expression line)
  (let ((forward (line->expression line))
	(conditional (cond 
		      ((string-index line #\<) <)
		      ((string-index line #\>) >)
		      (else #f)))
	(numbers (map string->number
		      (map match:substring
			   (list-matches "-?[0-9]+" line))))
	(parts (string-split line #\space)))
    (let ((transform-expr 
	   (if (string=? (cadddr parts) "+")
	       (λ (x) (- x (car numbers)))
	       (if (string=? (caddr parts) "acc")
		   (λ (x) (+ x (car numbers)))
		   (λ (x) (- (car numbers) x))))))

      ;;;; Way to test for non-invertable cases. Other methods fail
      (if (not conditional)
	  (λ (x) (list (transform-expr x)))
	  (λ (x) (filter (λ (y) (= (forward y) x))
			 (list x (transform-expr x))))))))


(define (line->generic-inverse-expression line)
  (let ((single-valued (line->inverse-expression line)))
    (λ (inputs) (delete-duplicates (append-map single-valued inputs)))))


(define (page->inverse-program lines)
  ;;;; Too slow - as shown by measured-inverse-program
  (apply compose (map line->generic-inverse-expression lines)))


;; (define* (measured-inverse-program lines inputs #:optional (total-lines -1) (current-line -1))
;;   (if (= total-lines -1)
;;       (measured-inverse-program lines inputs (length lines) 0)
;;       (let ((progress (format #f "~a/~a" current-line total-lines))
;; 	    (generation-size (length inputs)))
;; 	(format #t "Input size -> progress: ~a -> ~a~%" generation-size progress)
;; 	(if (null? lines)
;; 	    (length inputs)
;; 	    (measured-inverse-program (cdr lines)
;; 				      ((line->generic-inverse-expression (car lines)) inputs)
;; 				      total-lines
;; 				      (1+ current-line))))))




(define (part2)
  ((page->inverse-program +full-input+) '(2026)))
