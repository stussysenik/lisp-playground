;;;; run.lisp - One-command solution for loading and running everything

;; Get the current directory
(defparameter *current-directory* 
  (directory-namestring *load-truename*))

;; Load each file with absolute paths
(format t "~%Loading package.lisp...~%")
(load (merge-pathnames "../core/package.lisp" *current-directory*))

(format t "~%Loading beam.lisp...~%")
(load (merge-pathnames "../src/beam.lisp" *current-directory*))

(format t "~%Loading macros.lisp...~%")
(load (merge-pathnames "../src/macros.lisp" *current-directory*))

(format t "~%Loading tests.lisp...~%")
(load (merge-pathnames "../tests/tests.lisp" *current-directory*))

;; Print instructions
(format t "~%All files loaded successfully!~%")
(format t "~%IMPORTANT: Switch to the beam-calculator package with:~%")
(format t "  (in-package :beam-calculator)~%~%")
(format t "AVAILABLE COMMANDS:~%")
(format t "  (run-tests)         - Run basic tests~%")
(format t "  (run-all-tests)     - Run all tests with macros~%")
(format t "  (with-test-beam (b :length 5.0) (calculate-deflection b 2.5))~%")
(format t "                      - Create and test a custom beam~%") 