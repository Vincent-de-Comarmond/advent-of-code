#!/opt/homebrew/bin/guile -s
!#

(define-module (runner)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 format)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:export (main))


(define +day-part-rx+ "([0-9]{1,2})\\.([0-9]{1,2})")
(add-to-load-path (dirname (current-filename)))


(define (to-day-parts input-str)
  (let ((matched (string-match +day-part-rx+ input-str)))
    (if matched (list (string->number (match:substring matched 1))
		      (string->number (match:substring matched 2)))
	'())))


(define* (profile-report results #:optional (first #t))
  (if (not (null? results))
      (let ((row (car results)))
	(if first
	    (format #t "~10@a ~20@a ~10@a ~10@a ~10@a ~10@a~%" "Puzzle" "Result" "Number" "Min" "Mean" "Max"))
	(format #t "~10@a ~20@a ~10@a ~10,2e ~10,2e ~10,2e~%"
		(list-ref row 0)
		(list-ref row 1)
		(list-ref row 2)
		(list-ref row 3)
		(list-ref row 4)
		(list-ref row 5))
	(profile-report (cdr results) #f))))


(define* (simple-report results #:optional (first #t))
  (if (not (null? results))
      (let ((row (car results)))
	(if first
	    (format #t "~10@a ~20@a~%" "Puzzle" "Result"))
	(format #t "~10@a ~20@a~%" (car row) (cadr row))
	(simple-report (cdr results) #f))))


(define* (profile-me func #:key (n 25) (accum '()))
  (let* ((t0 (get-internal-run-time))
	 (result (func))
	 (dt (- (get-internal-run-time) t0))
	 (stats (cons dt accum))
	 (num (length stats))
	 (div internal-time-units-per-second))
    (if (= n 1)
	(list result 
	      num
	      (/ (apply min stats) div)
	      (/ (apply + stats) div num)
	      (/ (apply max stats) div))
	(profile-me func #:n (1- n) #:accum stats))))


(define (get-day-module n)
  (list (string->symbol (format #f "day~2,'0d" n))))


(define (get-part day part)
  (module-ref (resolve-interface (get-day-module day))
	      (string->symbol (format #f "part~d" part))))


(define* (run-day-part day-part #:optional (profile? #f))
  ;; (format #t "Running: day-part: ~s; profiling: ~s~%" day-part profile?)
  (let* ((day (car day-part))
	 (part (cadr day-part))
	 (func (get-part day part)))
    (if profile?
	(cons (format #f "~d.~d" day part) (profile-me func))
	(list (format #f "~d.~d" day part) (func)))))


(define (main args)
  (let* ((real-args (cdr args))
	 (profile? (member "--profile" real-args))
	 (func (λ (d) (run-day-part d profile?)))
	 (day-parts (if (member "--all" real-args)
			(map to-day-parts (list "1.1" "1.2"
						"2.1" "2.2"
						"3.1" "3.2"
						"4.1" "4.2"
						"5.1" "5.2"))
			(remove null? (map to-day-parts real-args))))
	 (results (map func day-parts)))
    (if profile?
	(profile-report results)
	(simple-report results))))


(main (command-line))
