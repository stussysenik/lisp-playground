;;;; src/tests.lisp - Tests for the beam deflection calculator

(format t "~%LOADING TESTS.LISP FILE...~%")

(in-package :hello-world)

;; Define the test function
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
  
  ;; Test case 2: Cantilever beam (we'll simulate with a very long beam)
  (let* ((test-beam-2 (make-beam :length 10.0
                                :elastic-modulus 70e9   ; Aluminum
                                :moment-inertia 2e-6
                                :load 5000             ; 5 kN
                                :load-position 0.0))   ; End load
         (expected-end -0.0298)  ; Expected end deflection in meters
         (actual-end (calculate-deflection test-beam-2 10.0))
         (tolerance 1e-3))  ; Tolerance for floating-point comparison
    
    (format t "Test 2: Cantilever beam simulation~%")
    (format t "  Expected end deflection: ~f mm~%" (* expected-end 1000))
    (format t "  Actual end deflection:   ~f mm~%" (* actual-end 1000))
    (format t "  Result: ~a~%~%" 
            (if (< (abs (- expected-end actual-end)) tolerance)
                "PASS"
                "FAIL")))
  
  ;; Test case 3: Verify symmetry for center-loaded beam
  (let* ((test-beam-3 (make-beam :length 4.0
                                :elastic-modulus 200e9  ; Steel
                                :moment-inertia 3e-6
                                :load 8000             ; 8 kN
                                :load-position 2.0))   ; Center load
         (left-quarter (calculate-deflection test-beam-3 1.0))
         (right-quarter (calculate-deflection test-beam-3 3.0))
         (tolerance 1e-10))  ; Tolerance for floating-point comparison
    
    (format t "Test 3: Symmetry check for center-loaded beam~%")
    (format t "  Left quarter deflection:  ~f mm~%" (* left-quarter 1000))
    (format t "  Right quarter deflection: ~f mm~%" (* right-quarter 1000))
    (format t "  Result: ~a~%~%" 
            (if (< (abs (- left-quarter right-quarter)) tolerance)
                "PASS"
                "FAIL")))
  
  (format t "All tests completed.~%"))

;; Simple test function
(defun simple-test ()
  (format t "Simple test function works!~%"))

;; Make sure to export the functions
(export '(run-beam-tests simple-test))

;; Debug output
(format t "~%tests.lisp loaded successfully~%")
(format t "~%Exported run-beam-tests from tests.lisp~%") 