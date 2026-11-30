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
