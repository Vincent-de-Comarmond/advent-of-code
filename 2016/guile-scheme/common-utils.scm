(define-module (common-utils)
  #:use-module (ice-9 ftw)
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
