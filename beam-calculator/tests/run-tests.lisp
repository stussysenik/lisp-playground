;;;; run-tests.lisp - Run beam deflection tests

(load "src/hello.lisp")
(load "src/beam.lisp")

(in-package :hello-world)

(defun run-beam-tests ()
  "Run a series of tests for the beam deflection calculator."
  (format t "~%BEAM DEFLECTION CALCULATOR TESTS~%")
  (format t "===============================~%~%")
  
  ;; Test case 1: Simple beam with center load
  (let* ((test-beam-1 (make-beam :length 6.0
                                :elastic-modulus 200e9  ; Steel
                                :moment-inertia 5e-6
                                :load 10000            ; 10 kN
                                :load-position 3.0))   ; Center load
         (expected-center -0.006)  ; Expected center deflection in meters
         (actual-center (calculate-deflection test-beam-1 3.0))
         (tolerance 1e-4))  ; Tolerance for floating-point comparison
    
    (format t "Test 1: Simple beam with center load~%")
    (format t "  Expected center deflection: ~f mm~%" (* expected-center 1000))
    (format t "  Actual center deflection:   ~f mm~%" (* actual-center 1000))
    (format t "  Result: ~a~%~%" 
            (if (< (abs (- expected-center actual-center)) tolerance)
                "PASS"
                "FAIL")))
  
  (format t "All tests completed.~%"))

;; Run the tests immediately
(run-beam-tests) 