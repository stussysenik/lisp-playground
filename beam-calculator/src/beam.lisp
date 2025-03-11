;;;; src/beam.lisp - Beam deflection calculator for engineering applications

(in-package :hello-world)

;; Define a structure to hold beam properties
(defstruct beam
  length          ; Length of beam (m)
  elastic-modulus ; Young's modulus (Pa)
  moment-inertia  ; Moment of inertia (m^4)
  load            ; Point load (N)
  load-position)  ; Position of load from left support (m)

;; Calculate deflection at position x for a simply supported beam with point load
(defun calculate-deflection (beam x)
  "Calculate the deflection at position x for a simply supported beam with a point load.
   Returns the deflection in meters."
  (let* ((L (beam-length beam))
         (E (beam-elastic-modulus beam))
         (I (beam-moment-inertia beam))
         (P (beam-load beam))
         (a (beam-load-position beam))
         (b (- L a)))
    
    ;; Different equations depending on which side of the load we're calculating
    (if (<= x a)
        ;; Deflection formula for 0 ≤ x ≤ a
        (* (/ (* P b) (* 6 E I L))
           (- (* (+ (* 3 L) b) x)
              (* (/ x L) (+ (* 3 L) b) x x)))
        
        ;; Deflection formula for a ≤ x ≤ L
        (* (/ (* P a) (* 6 E I L))
           (- (* (+ (* 3 L) a) (- L x))
              (* (/ (- L x) L) (+ (* 3 L) a) (- L x) (- L x)))))))

;; Function to get a numeric input with validation
(defun get-numeric-input (prompt min max)
  "Get a numeric input from the user with validation."
  (format t "~a (between ~a and ~a): " prompt min max)
  (finish-output)
  (let ((input (read)))
    (if (and (numberp input) (>= input min) (<= input max))
        input
        (progn
          (format t "Invalid input. Please enter a number between ~a and ~a.~%" min max)
          (get-numeric-input prompt min max)))))

;; Interactive beam analysis function
(defun beam-analysis ()
  "Interactive beam deflection calculator."
  (format t "~%BEAM DEFLECTION CALCULATOR~%")
  (format t "=======================~%~%")
  
  ;; Get beam properties from user
  (let* ((length (get-numeric-input "Enter beam length (m)" 0.1 100.0))
         (e-modulus (get-numeric-input "Enter Young's modulus (GPa)" 1.0 1000.0))
         (moment-inertia (get-numeric-input "Enter moment of inertia (cm^4)" 0.1 10000.0))
         (load (get-numeric-input "Enter point load (kN)" 0.1 1000.0))
         (load-position (get-numeric-input "Enter load position from left (m)" 0.0 length))
         
         ;; Convert units to SI
         (e-modulus-si (* e-modulus 1e9))        ; GPa to Pa
         (moment-inertia-si (* moment-inertia 1e-8)) ; cm^4 to m^4
         (load-si (* load 1000))                 ; kN to N
         
         ;; Create beam structure
         (beam (make-beam :length length
                          :elastic-modulus e-modulus-si
                          :moment-inertia moment-inertia-si
                          :load load-si
                          :load-position load-position)))
    
    ;; Display results
    (format t "~%RESULTS:~%")
    (format t "========~%")
    
    ;; Calculate and display deflection at key points
    (let ((max-deflection 0)
          (max-position 0))
      
      ;; Check deflection at multiple points to find maximum
      (dotimes (i 21)
        (let* ((position (* (/ i 20) length))
               (deflection (calculate-deflection beam position)))
          
          ;; Track maximum deflection
          (when (< deflection max-deflection)
            (setf max-deflection deflection)
            (setf max-position position))
          
          ;; Print deflection at this position
          (format t "Deflection at x=~5,2f m: ~10,6f mm~%" 
                  position (* deflection 1000))))
      
      ;; Display maximum deflection
      (format t "~%Maximum deflection of ~10,6f mm occurs at x=~5,2f m~%" 
              (* max-deflection 1000) max-position))))

;; Function to calculate and plot beam deflection curve
(defun plot-beam-deflection (beam &optional (points 50))
  "Generate a simple ASCII plot of the beam deflection curve."
  (let* ((length (beam-length beam))
         (deflections (make-array points))
         max-deflection)
    
    ;; Calculate deflections at each point
    (dotimes (i points)
      (let* ((x (* (/ i (1- points)) length))
             (deflection (calculate-deflection beam x)))
        (setf (aref deflections i) deflection)
        (when (or (not max-deflection) (< deflection max-deflection))
          (setf max-deflection deflection))))
    
    ;; Plot settings
    (let* ((plot-height 20)
           (scale-factor (/ plot-height (abs max-deflection)))
           (plot-width points))
      
      ;; Draw the plot
      (format t "~%BEAM DEFLECTION CURVE~%")
      (format t "====================~%")
      (format t "Length: ~a m, Load: ~a kN at position ~a m~%" 
              (beam-length beam) 
              (/ (beam-load beam) 1000) 
              (beam-load-position beam))
      
      ;; Draw the plot (inverted since deflection is negative)
      (dotimes (y (1+ plot-height))
        (format t "~%")
        (dotimes (x plot-width)
          (let* ((deflection (aref deflections x))
                 (plot-y (round (* deflection scale-factor))))
            (if (= y plot-y)
                (format t "*")
                (if (= y 0)
                    (format t "-")
                    (format t " ")))))))))

;; Example function to demonstrate the beam calculator
(defun beam-demo ()
  "Run a demonstration of the beam calculator with preset values."
  (let* ((beam (make-beam :length 5.0
                          :elastic-modulus 200e9  ; Steel (200 GPa)
                          :moment-inertia 4e-6    ; I-beam example
                          :load 10000             ; 10 kN
                          :load-position 2.5)))   ; Center load
    
    (format t "~%BEAM DEFLECTION DEMO~%")
    (format t "===================~%")
    (format t "Steel beam (E=200 GPa), length 5m, with 10 kN center load~%")
    
    ;; Calculate deflection at key points
    (format t "~%Deflection at key points:~%")
    (dolist (pos '(0.0 1.25 2.5 3.75 5.0))
      (format t "At x=~5,2f m: ~10,6f mm~%" 
              pos (* (calculate-deflection beam pos) 1000)))
    
    ;; Plot the deflection curve
    (plot-beam-deflection beam)
    
    ;; Return the beam for further experimentation
    beam))

(format t "~%beam.lisp loaded successfully~%") 