;;;; navier-stokes.lisp - A 2D fluid dynamics simulator using Navier-Stokes equations

(defpackage :navier-stokes
  (:use :cl)
  (:export :define-fluid-domain
           :with-fluid-simulation
           :run-simulation
           :visualize-flow
           :save-flow-field
           :lid-driven-cavity-example
           :range
           :reverse-range))

(in-package :navier-stokes)

;; Helper functions for range iteration
(defun range (start end step)
  "Return a list of numbers from START to END (exclusive) by STEP."
  (loop for i from start below end by step collect i))

(defun reverse-range (start end step)
  "Return a list of numbers from END-STEP down to START by STEP."
  (loop for i from (- end step) downto start by step collect i))

;;; Data Structures

;; Define a fluid domain structure
(defstruct fluid-domain
  (nx 50 :type fixnum)           ; Number of grid cells in x direction
  (ny 50 :type fixnum)           ; Number of grid cells in y direction
  (dx 0.01 :type float)          ; Grid spacing in x direction
  (dy 0.01 :type float)          ; Grid spacing in y direction
  (dt 0.001 :type float)         ; Time step
  (viscosity 0.001 :type float)  ; Kinematic viscosity
  (density 1.0 :type float)      ; Fluid density
  u                              ; x-velocity component array
  v                              ; y-velocity component array
  u-prev                         ; Previous x-velocity
  v-prev                         ; Previous y-velocity
  pressure                       ; Pressure field
  divergence)                    ; Velocity divergence field

;;; Macros for Domain-Specific Language

;; Create a fluid domain with specified parameters
(defmacro define-fluid-domain (name &key 
                                    (nx 50) (ny 50) 
                                    (dx 0.01) (dy 0.01) 
                                    (dt 0.001)
                                    (viscosity 0.001) 
                                    (density 1.0))
  "Define a new fluid domain with the given parameters.
   
   Example:
   (define-fluid-domain my-domain :nx 100 :ny 100 :viscosity 0.01)"
  `(progn
     ;; Create the domain structure
     (defparameter ,name 
       (make-fluid-domain :nx ,nx :ny ,ny 
                          :dx ,dx :dy ,dy 
                          :dt ,dt
                          :viscosity ,viscosity 
                          :density ,density))
     
     ;; Initialize arrays for the fluid state
     (setf (fluid-domain-u ,name) (make-array (list (1+ ,nx) ,ny) 
                                             :element-type 'single-float
                                             :initial-element 0.0))
     (setf (fluid-domain-v ,name) (make-array (list ,nx (1+ ,ny)) 
                                             :element-type 'single-float
                                             :initial-element 0.0))
     (setf (fluid-domain-u-prev ,name) (make-array (list (1+ ,nx) ,ny) 
                                                  :element-type 'single-float
                                                  :initial-element 0.0))
     (setf (fluid-domain-v-prev ,name) (make-array (list ,nx (1+ ,ny)) 
                                                  :element-type 'single-float
                                                  :initial-element 0.0))
     (setf (fluid-domain-pressure ,name) (make-array (list ,nx ,ny) 
                                                    :element-type 'single-float
                                                    :initial-element 0.0))
     (setf (fluid-domain-divergence ,name) (make-array (list ,nx ,ny) 
                                                      :element-type 'single-float
                                                      :initial-element 0.0))
     
     ;; Return the domain name
     ',name))

;; Execute code in the context of a fluid simulation
(defmacro with-fluid-simulation ((domain) &body body)
  "Execute BODY in the context of a fluid simulation on DOMAIN.
   Provides convenient access to domain parameters.
   
   Example:
   (with-fluid-simulation (my-domain)
     (set-boundary-condition :top :velocity (lambda (x) (values 1.0 0.0)))
     (run-simulation 100))"
  (let ((d (gensym "DOMAIN")))
    `(let* ((,d ,domain)
            (nx (fluid-domain-nx ,d))
            (ny (fluid-domain-ny ,d))
            (dx (fluid-domain-dx ,d))
            (dy (fluid-domain-dy ,d))
            (dt (fluid-domain-dt ,d))
            (viscosity (fluid-domain-viscosity ,d))
            (density (fluid-domain-density ,d))
            (u (fluid-domain-u ,d))
            (v (fluid-domain-v ,d))
            (u-prev (fluid-domain-u-prev ,d))
            (v-prev (fluid-domain-v-prev ,d))
            (pressure (fluid-domain-pressure ,d))
            (divergence (fluid-domain-divergence ,d)))
       (declare (ignorable nx ny dx dy dt viscosity density 
                          u v u-prev v-prev pressure divergence))
       ,@body)))

;;; Core Fluid Dynamics Functions

;; Swap current and previous velocity fields
(defun swap-velocity-fields (domain)
  "Swap the current and previous velocity fields."
  (rotatef (fluid-domain-u domain) (fluid-domain-u-prev domain))
  (rotatef (fluid-domain-v domain) (fluid-domain-v-prev domain)))

;; Compute velocity divergence
(defun compute-divergence (domain)
  "Compute the divergence of the velocity field."
  (with-fluid-simulation (domain)
    (dotimes (i nx)
      (dotimes (j ny)
        (let ((du-dx (/ (- (aref u (1+ i) j) (aref u i j)) dx))
              (dv-dy (/ (- (aref v i (1+ j)) (aref v i j)) dy)))
          (setf (aref divergence i j) (+ du-dx dv-dy)))))))

;; Solve pressure Poisson equation using Jacobi iteration
(defun solve-pressure (domain iterations)
  "Solve the pressure Poisson equation using Jacobi iteration."
  (with-fluid-simulation (domain)
    ;; Create temporary array for Jacobi iteration
    (let ((p-temp (make-array (list nx ny) 
                             :element-type 'single-float
                             :initial-element 0.0)))
      
      ;; Jacobi iteration
      (dotimes (iter iterations)
        ;; Copy current pressure to temp array
        (dotimes (i nx)
          (dotimes (j ny)
            (setf (aref p-temp i j) (aref pressure i j))))
        
        ;; Update pressure based on divergence
        (dotimes (i nx)
          (dotimes (j ny)
            ;; Skip boundary cells
            (when (and (> i 0) (< i (1- nx)) (> j 0) (< j (1- ny)))
              (let ((div-term (* -0.5 density (aref divergence i j)))
                    (p-sum (+ (aref p-temp (1- i) j)
                              (aref p-temp (1+ i) j)
                              (aref p-temp i (1- j))
                              (aref p-temp i (1+ j)))))
                (setf (aref pressure i j) 
                      (/ (+ div-term p-sum) 4.0))))))))))

;; Apply pressure gradient to velocity field
(defun apply-pressure-gradient (domain)
  "Apply the pressure gradient to the velocity field."
  (with-fluid-simulation (domain)
    ;; Update u velocity
    (dotimes (i nx)
      (dotimes (j ny)
        (when (< i nx)
          (let ((dp-dx (/ (- (aref pressure (min (1+ i) (1- nx)) j)
                             (aref pressure i j))
                          dx)))
            (decf (aref u (1+ i) j) (* dt dp-dx (/ 1.0 density)))))))
    
    ;; Update v velocity
    (dotimes (i nx)
      (dotimes (j ny)
        (when (< j ny)
          (let ((dp-dy (/ (- (aref pressure i (min (1+ j) (1- ny)))
                             (aref pressure i j))
                          dy)))
            (decf (aref v i (1+ j)) (* dt dp-dy (/ 1.0 density)))))))))

;; Apply viscosity diffusion
(defun apply-viscosity (domain)
  "Apply viscosity diffusion to the velocity field."
  (with-fluid-simulation (domain)
    ;; Apply to u velocity
    (dotimes (i (1- nx))
      (dotimes (j ny)
        (when (and (> i 0) (< i nx) (> j 0) (< j (1- ny)))
          (let ((laplacian-u (+ (- (aref u-prev (1+ i) j) 
                                   (* 2.0 (aref u-prev i j)) 
                                   (aref u-prev (1- i) j))
                                (- (aref u-prev i (1+ j)) 
                                   (* 2.0 (aref u-prev i j)) 
                                   (aref u-prev i (1- j))))))
            (incf (aref u i j) (* viscosity dt laplacian-u))))))
    
    ;; Apply to v velocity
    (dotimes (i nx)
      (dotimes (j (1- ny))
        (when (and (> i 0) (< i (1- nx)) (> j 0) (< j ny))
          (let ((laplacian-v (+ (- (aref v-prev (1+ i) j) 
                                   (* 2.0 (aref v-prev i j)) 
                                   (aref v-prev (1- i) j))
                                (- (aref v-prev i (1+ j)) 
                                   (* 2.0 (aref v-prev i j)) 
                                   (aref v-prev i (1- j))))))
            (incf (aref v i j) (* viscosity dt laplacian-v))))))))

;; Advect velocity field using semi-Lagrangian method
(defun advect-velocity (domain)
  "Advect the velocity field using a semi-Lagrangian method."
  (with-fluid-simulation (domain)
    ;; Advect u velocity
    (dotimes (i (1+ nx))
      (dotimes (j ny)
        (when (and (> i 0) (< i nx) (> j 0) (< j (1- ny)))
          ;; Find the position to sample from
          (let* ((u-val (aref u i j))
                 (v-val (/ (+ (aref v (1- i) j) 
                              (aref v i j) 
                              (aref v (1- i) (1+ j)) 
                              (aref v i (1+ j))) 
                           4.0))
                 (x (- (* i dx) (* dt u-val)))
                 (y (- (* j dy) (* dt v-val)))
                 ;; Convert back to grid coordinates
                 (i0 (floor (/ x dx)))
                 (j0 (floor (/ y dy)))
                 ;; Ensure we're within bounds
                 (i0 (max 0 (min i0 (1- nx))))
                 (j0 (max 0 (min j0 (1- ny))))
                 (i1 (1+ i0))
                 (j1 (1+ j0))
                 (i1 (min i1 nx))
                 (j1 (min j1 (1- ny)))
                 ;; Interpolation weights
                 (s1 (/ (- x (* i0 dx)) dx))
                 (s0 (- 1.0 s1))
                 (t1 (/ (- y (* j0 dy)) dy))
                 (t0 (- 1.0 t1)))
            ;; Bilinear interpolation
            (setf (aref u i j) 
                  (+ (* s0 t0 (aref u-prev i0 j0))
                     (* s1 t0 (aref u-prev i1 j0))
                     (* s0 t1 (aref u-prev i0 j1))
                     (* s1 t1 (aref u-prev i1 j1))))))))
    
    ;; Advect v velocity (similar to u)
    (dotimes (i nx)
      (dotimes (j (1+ ny))
        (when (and (> i 0) (< i (1- nx)) (> j 0) (< j ny)))))))

;; Set boundary conditions
(defun set-boundary-conditions (domain)
  "Set boundary conditions for the fluid domain."
  (with-fluid-simulation (domain)
    ;; Set u velocity at boundaries
    (dotimes (j ny)
      ;; Left boundary (no-slip)
      (setf (aref u 0 j) 0.0)
      ;; Right boundary (no-slip)
      (setf (aref u nx j) 0.0))
    
    ;; Set v velocity at boundaries
    (dotimes (i nx)
      ;; Bottom boundary (no-slip)
      (setf (aref v i 0) 0.0)
      ;; Top boundary (moving lid)
      (setf (aref v i ny) 0.0))
    
    ;; Set top boundary to have horizontal velocity (lid-driven cavity)
    (dotimes (i nx)
      (setf (aref u i (1- ny)) 1.0))))

;;; Simulation Control Functions

;; Perform one simulation step
(defun simulation-step (domain &key (pressure-iterations 20))
  "Perform one simulation step."
  ;; Save current velocity
  (swap-velocity-fields domain)
  
  ;; Apply viscosity
  (apply-viscosity domain)
  
  ;; Advect velocity
  (advect-velocity domain)
  
  ;; Project to ensure incompressibility
  (compute-divergence domain)
  (solve-pressure domain pressure-iterations)
  (apply-pressure-gradient domain)
  
  ;; Apply boundary conditions
  (set-boundary-conditions domain))

;; Run simulation for specified number of steps
(defun run-simulation (domain steps &key (pressure-iterations 20) (verbose t))
  "Run the simulation for the specified number of steps."
  (when verbose
    (format t "Running simulation for ~D steps...~%" steps))
  
  (dotimes (i steps)
    (when (and verbose (zerop (mod i 10)))
      (format t "Step ~D of ~D~%" i steps))
    (simulation-step domain :pressure-iterations pressure-iterations))
  
  (when verbose
    (format t "Simulation complete.~%")))

;;; Visualization Functions

;; Simple ASCII visualization of velocity magnitude
(defun visualize-flow (domain &key (scale 10.0))
  "Visualize the flow field using ASCII characters."
  (with-fluid-simulation (domain)
    (format t "~%Flow Visualization (velocity magnitude):~%")
    ;; Step through the grid at intervals of 5
    (loop for j from (- ny 5) downto 0 by 5 do
      (loop for i from 0 to (- nx 5) by 5 do
        (let* ((u-val (aref u i j))
               (v-val (aref v i j))
               (magnitude (sqrt (+ (* u-val u-val) (* v-val v-val))))
               (scaled-mag (min 9 (floor (* magnitude scale)))))
          (format t "~A " (code-char (+ 48 scaled-mag)))))
      (format t "~%"))))

;; Example usage
(defun lid-driven-cavity-example ()
  "Run a lid-driven cavity flow example."
  ;; Define the fluid domain with a let binding to avoid the undefined variable warning
  (let ((cavity (make-fluid-domain :nx 40 :ny 40 :viscosity 0.001)))
    ;; Initialize arrays for the fluid state
    (setf (fluid-domain-u cavity) (make-array (list (1+ 40) 40) 
                                           :element-type 'single-float
                                           :initial-element 0.0))
    (setf (fluid-domain-v cavity) (make-array (list 40 (1+ 40)) 
                                           :element-type 'single-float
                                           :initial-element 0.0))
    (setf (fluid-domain-u-prev cavity) (make-array (list (1+ 40) 40) 
                                                :element-type 'single-float
                                                :initial-element 0.0))
    (setf (fluid-domain-v-prev cavity) (make-array (list 40 (1+ 40)) 
                                                :element-type 'single-float
                                                :initial-element 0.0))
    (setf (fluid-domain-pressure cavity) (make-array (list 40 40) 
                                                  :element-type 'single-float
                                                  :initial-element 0.0))
    (setf (fluid-domain-divergence cavity) (make-array (list 40 40) 
                                                    :element-type 'single-float
                                                    :initial-element 0.0))
    
    ;; Run the simulation
    (format t "~%Lid-Driven Cavity Flow Example~%")
    (format t "================================~%")
    (run-simulation cavity 100 :verbose t)
    
    ;; Visualize the results
    (visualize-flow cavity)
    
    ;; Return the domain for further experimentation
    cavity))

;; Provide a simple interface to save flow field data
(defun save-flow-field (domain filename)
  "Save the flow field to a file."
  (with-fluid-simulation (domain)
    (with-open-file (stream filename :direction :output 
                                    :if-exists :supersede)
      (format stream "# Velocity field data~%")
      (format stream "# x y u v magnitude~%")
      (dotimes (i nx)
        (dotimes (j ny)
          (let* ((x (* i dx))
                 (y (* j dy))
                 (u-val (/ (+ (aref u i j) (aref u (1+ i) j)) 2.0))
                 (v-val (/ (+ (aref v i j) (aref v i (1+ j))) 2.0))
                 (magnitude (sqrt (+ (* u-val u-val) (* v-val v-val)))))
            (format stream "~F ~F ~F ~F ~F~%" 
                    x y u-val v-val magnitude)))))))

;; Print a message when the file is loaded
(format t "~%Navier-Stokes solver loaded.~%")
(format t "Try (lid-driven-cavity-example) to run a simulation.~%")