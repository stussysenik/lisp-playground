;;;; run-all.lisp - One-command solution for loading and running everything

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

(format t "~%Loading macros.lisp...~%")
(load (merge-pathnames "src/macros.lisp" *current-directory*))

(format t "~%Loading tests.lisp...~%")
(load (merge-pathnames "src/tests.lisp" *current-directory*))

;; Print instructions
(format t "~%All files loaded successfully!~%")
(format t "~%IMPORTANT: Switch to the hello-world package with:~%")
(format t "  (in-package :hello-world)~%~%")
(format t "AVAILABLE COMMANDS:~%")
(format t "  (run-beam-tests)    - Run the original tests~%")
(format t "  (run-all-beam-tests) - Run tests using macros~%")
(format t "  (with-test-beam (b :length 5.0) (calculate-deflection b 2.5))~%")
(format t "                      - Create and test a custom beam~%") 