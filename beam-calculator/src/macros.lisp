;;;; macros.lisp - Examples of Common Lisp macros for the beam calculator project

(in-package :hello-world)

;;;; UTILITY MACROS

;; A simple macro for testing values with better output
(defmacro test-case (name expected actual &optional (test 'equal) (tolerance 1e-4))
  "Create a test case that compares EXPECTED with ACTUAL using TEST function.
   For floating-point comparisons, uses TOLERANCE (default 1e-4)."
  `(let ((result ,actual)
         (expected-value ,expected))
     (format t "Test: ~a~%" ,name)
     (format t "  Expected: ~a~%" expected-value)
     (format t "  Actual:   ~a~%" result)
     (if (eq ,test 'approx=)
         ;; For floating point comparison
         (let ((diff (abs (- expected-value result))))
           (format t "  Difference: ~g~%" diff)
           (format t "  Result:   ~a~%~%" 
                   (if (< diff ,tolerance) "PASS" "FAIL")))
         ;; For exact comparison
         (format t "  Result:   ~a~%~%" 
                 (if (funcall ,test expected-value result) "PASS" "FAIL")))))

;; A macro for timing code execution
(defmacro with-timing (&body body)
  "Execute BODY and print how long it took."
  (let ((start-time (gensym "START-TIME"))
        (result (gensym "RESULT")))
    `(let* ((,start-time (get-internal-real-time))
            (,result (progn ,@body))
            (elapsed (/ (- (get-internal-real-time) ,start-time) 
                        internal-time-units-per-second)))
       (format t "~&Execution took ~f seconds~%" elapsed)
       ,result)))

;; A macro to simplify beam creation and testing
(defmacro with-test-beam ((beam-var &key length (e 200e9) (i 5e-6) (load 10000) (position nil)) 
                          &body body)
  "Create a beam with the given parameters and execute BODY with it bound to BEAM-VAR."
  (let ((pos (or position `(/ ,length 2.0))))
    `(let ((,beam-var (make-beam :length ,length
                                :elastic-modulus ,e
                                :moment-inertia ,i
                                :load ,load
                                :load-position ,pos)))
       (format t "~&Created beam:~%")
       (format t "  Length: ~a m~%" (beam-length ,beam-var))
       (format t "  E: ~g Pa~%" (beam-elastic-modulus ,beam-var))
       (format t "  I: ~g m^4~%" (beam-moment-inertia ,beam-var))
       (format t "  Load: ~g N at position ~a m~%~%" 
               (beam-load ,beam-var) 
               (beam-load-position ,beam-var))
       ,@body)))

;; A macro to run all beam tests with one command
(defmacro run-all-beam-tests ()
  "Run all beam tests with timing information."
  `(with-timing
     (format t "~%RUNNING ALL BEAM TESTS~%")
     (format t "===================~%~%")
     
     ;; Steel beam test
     (with-test-beam (steel-beam :length 6.0 :e 200e9 :i 5e-6 :load 10000 :position 3.0)
       (test-case "Steel beam center deflection" 
                  -0.006 
                  (calculate-deflection steel-beam 3.0)
                  'approx=))
     
     ;; Aluminum beam test
     (with-test-beam (alum-beam :length 4.0 :e 70e9 :i 3e-6 :load 5000 :position 2.0)
       (test-case "Aluminum beam center deflection" 
                  -0.00595 
                  (calculate-deflection alum-beam 2.0)
                  'approx=))
     
     ;; Symmetry test
     (with-test-beam (sym-beam :length 4.0 :position 2.0)
       (let ((left-quarter (calculate-deflection sym-beam 1.0))
             (right-quarter (calculate-deflection sym-beam 3.0)))
         (test-case "Beam deflection symmetry"
                    left-quarter
                    right-quarter
                    'approx=
                    1e-10)))
     
     (format t "All tests completed.~%")))

;; Define a helper function for approximate equality
(defun approx= (a b &optional (tolerance 1e-4))
  "Return true if A and B are approximately equal within TOLERANCE."
  (< (abs (- a b)) tolerance))

;; Export the macros and functions
(export '(test-case with-timing with-test-beam run-all-beam-tests approx=))

;; Print a message when the file is loaded
(format t "~%Macros loaded successfully. Try (run-all-beam-tests) to run all tests.~%") 