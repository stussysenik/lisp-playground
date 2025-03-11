;;;; load-all.lisp - Load all files in the correct order

;; Get the current directory
(defparameter *current-directory* 
  (directory-namestring *load-truename*))

;; Print the current directory for debugging
(format t "~%Current directory: ~a~%" *current-directory*)

;; Load each file with absolute paths
(format t "~%Loading hello.lisp...~%")
(load (merge-pathnames "src/hello.lisp" *current-directory*))

(format t "~%Loading beam.lisp...~%")
(load (merge-pathnames "src/beam.lisp" *current-directory*))

(format t "~%Loading tests.lisp...~%")
(load (merge-pathnames "src/tests.lisp" *current-directory*))

(format t "~%All files loaded successfully!~%")
(format t "~%You can now use (in-package :hello-world) and call (run-beam-tests)~%") 