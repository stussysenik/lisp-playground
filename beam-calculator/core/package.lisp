(defpackage :beam-calculator
  (:use :cl)
  (:export 
   ;; Beam structure and functions
   :beam
   :make-beam
   :beam-length
   :beam-elastic-modulus
   :beam-moment-inertia
   :beam-load
   :beam-load-position
   :calculate-deflection
   
   ;; Macros and utilities
   :with-test-beam
   :test-case
   :with-timing
   :approx=
   
   ;; Testing functions
   :run-tests
   :run-all-tests))

(in-package :beam-calculator)

(format t "~%Package definitions loaded successfully~%") 