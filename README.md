# IDE
- the package you're thinking of is called Portacle

# Fun tools to play with:
- OpenMusic
- cl-collider

# How to run the Navier-Stokes solver
```
;; 1. Start SBCL
rlwrap sbcl

;; 2. Load the file
(load "utils/run-navier-stokes")

;; 3. Switch to the package
(in-package :navier-stokes)

;; 4. Run the example (this creates and returns a fluid domain)
(lid-driven-cavity-example)

;; 5. Now you can create your own domain if you want
(define-fluid-domain my-domain :nx 60 :ny 60)

;; 6. Run simulation on your custom domain
(run-simulation my-domain 100)

;; 7. Visualize results
(visualize-flow my-domain)
```

# Beam Calculator

A beam deflection calculator implemented in Common Lisp, demonstrating structural engineering calculations and the power of Lisp macros.

## Quick Test Instructions

```bash
# Start SBCL with command history support
rlwrap sbcl

# In the SBCL REPL:
# Load everything
(load "run.lisp")

# Switch to the package
(in-package :beam-calculator)

# Run the tests
(run-tests)
```

## Features

- Calculate beam deflections for various materials and dimensions
- Interactive beam analysis through the REPL
- Utility macros for testing and beam creation

## Using the Beam Calculator

```lisp
;; Create a beam (steel, 6m length, 10kN center load)
(defparameter *beam* (make-beam :length 6.0
                               :elastic-modulus 200e9
                               :moment-inertia 5e-6
                               :load 10000
                               :load-position 3.0))

;; Calculate deflection at center
(calculate-deflection *beam* 3.0)  ; => -0.006 (meters)

;; Or use the with-test-beam macro
(with-test-beam (b :length 5.0 :load 8000)
  (format t "Center deflection: ~f mm~%" 
          (* (calculate-deflection b 2.5) 1000)))
```

## Using ASDF

```lisp
;; Load the system definition
(asdf:load-asd "beam-calculator.asd")

;; Load the system
(ql:quickload :beam-calculator)

;; Switch to the package
(in-package :beam-calculator)
```

## Key Concepts

- **Beam Deflection**: Calculated using standard beam theory equations
- **Common Lisp Macros**: Code that generates code at compile time
- **REPL-Driven Development**: Interactive refinement of code

## Useful Commands

- Start SBCL with command history: `rlwrap sbcl`
- Exit SBCL: `(quit)` or Ctrl+D
- Switch packages: `(in-package :beam-calculator)`
- Force recompile: `(ql:quickload :beam-calculator :force t)` 
