(uiop:define-package my-project
  (:use #:cl))
(in-package #:my-project)

;; blah blah blah.

(defun hello (name)
  (format nil "Hello, ~A!" name))

(defun hello-world ()
  ;;
  (print "hello world!"))
