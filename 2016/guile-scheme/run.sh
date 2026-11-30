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


(define (report results)
  (let* ((n (length results))
	 (_min (/ (apply min results) 1e9))
	 (_mean (/ (apply + results) (* 1e9 n)))
	 (_max (/ (apply max results) 1e9)))
    (format #t "~10@a ~10@a ~10@a ~10@a~%" "Number" "Min" "Mean" "Max")
    (format #t "~10@a ~10@a ~10@a ~10@a~%" n _min _mean _max)))


(define* (profile-me func #:key (n 25) (accum '()))
  (let ((t0 (get-internal-run-time)))
    (if (= n 1)
	(begin
	  (let ((result (func)))
	    (report (cons (- (get-internal-run-time) t0) accum))
	    result))
	(begin
	  (func)
	  (profile-me func
		      #:n (- n 1)
		      #:accum (cons (- (get-internal-run-time) t0) accum))))))


(define (get-day-module n)
  (list (string->symbol (format #f "day~2,'0d" n))))


(define (get-part day part)
  (module-ref (resolve-interface (get-day-module day))
	      (string->symbol (format #f "part~d" part))))


(define* (run-day-part day-part #:optional (profile? #f))
  (format #t "Running: day-part: ~s; profiling: ~s~%" day-part profile?)
  (let ((func (get-part (car day-part) (cadr day-part))))
    (if profile?
	(format #t "~s~%" (profile-me func))
	(format #t "~s~%" (func)))))


(define (main args)
  (let* ((real-args (cdr args))
	 (profile? (member "--profile" real-args))
	 (func (λ (d) (run-day-part d profile?)))
	 (day-parts (if (member "--all" real-args)
			(map to-day-parts (list "1.1"))
			(remove null? (map to-day-parts real-args)))))
    (map func day-parts)))


(main (command-line))
