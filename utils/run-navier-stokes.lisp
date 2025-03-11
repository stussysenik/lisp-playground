;;;; run-navier-stokes.lisp - One-command solution for loading the fluid dynamics simulator

;; Get the current directory
(defparameter *current-directory* 
  (directory-namestring *load-truename*))

;; Load the Navier-Stokes file with absolute path
(format t "~%Loading navier-stokes.lisp...~%")
(load (merge-pathnames "../src/fluid-dynamics/navier-stokes.lisp" *current-directory*))

;; Print instructions
(format t "~%Navier-Stokes simulator loaded successfully!~%")
(format t "~%IMPORTANT: Switch to the navier-stokes package with:~%")
(format t "  (in-package :navier-stokes)~%~%")
(format t "AVAILABLE COMMANDS:~%")
(format t "  (lid-driven-cavity-example)  - Run the example simulation~%")
(format t "  (define-fluid-domain my-domain :nx 60 :ny 60)~%")
(format t "                               - Create a custom fluid domain~%")
(format t "  (run-simulation my-domain 100) - Run a simulation~%")
(format t "  (visualize-flow my-domain)   - Visualize the results~%") 