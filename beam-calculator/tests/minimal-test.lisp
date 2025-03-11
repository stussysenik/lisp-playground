(in-package :hello-world)

(defun minimal-test ()
  (format t "Minimal test function works!~%"))

(export 'minimal-test)

(format t "~%minimal-test.lisp loaded successfully~%") 