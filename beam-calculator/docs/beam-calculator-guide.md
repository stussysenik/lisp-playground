# Common Lisp Beam Calculator

A comprehensive beam deflection calculator implemented in Common Lisp, demonstrating the power of macros and interactive development.

## Project Overview

This project implements a beam deflection calculator for engineering applications. It calculates the deflection of simply supported beams under point loads using standard beam theory equations.

## Key Features

- Calculate beam deflections for various materials and dimensions
- Interactive beam analysis through the REPL
- Powerful macros for testing and beam creation
- Comprehensive test suite

## Project Structure

```
lisp-playground/
├── hello-world.asd       # ASDF system definition
├── run-all.lisp          # One-command loader
└── src/
    ├── hello.lisp        # Package definitions
    ├── beam.lisp         # Beam calculation functions
    ├── macros.lisp       # Utility macros
    └── tests.lisp        # Test functions
```

## Getting Started

### Loading the Project

```lisp
;; Load everything with one command
(load "run-all.lisp")

;; Switch to the hello-world package
(in-package :hello-world)
```

### Using the Beam Calculator

```lisp
;; Create a beam
(defparameter *my-beam* (make-beam :length 6.0
                                  :elastic-modulus 200e9  ; Steel
                                  :moment-inertia 5e-6
                                  :load 10000            ; 10 kN
                                  :load-position 3.0))   ; Center load

;; Calculate deflection at a specific point
(calculate-deflection *my-beam* 3.0)  ; Deflection at center

;; Or use the with-test-beam macro
(with-test-beam (b :length 5.0 :load 8000)
  (format t "Center deflection: ~f mm~%" 
          (* (calculate-deflection b 2.5) 1000)))
```

## Macros in Action

This project demonstrates several powerful Common Lisp macros:

### 1. with-test-beam

Creates a beam with specified parameters and executes code with it:

```lisp
(with-test-beam (beam-var :length 4.0 :e 70e9 :i 3e-6 :load 5000)
  ;; Code that uses beam-var
  (calculate-deflection beam-var 2.0))
```

### 2. test-case

Compares expected and actual values with better output:

```lisp
(test-case "My test" 
           expected-value 
           actual-value
           'approx=)  ;; Use approximate equality for floating point
```

### 3. with-timing

Measures execution time of code:

```lisp
(with-timing
  ;; Code to time
  (run-all-beam-tests))
```

### 4. run-all-beam-tests

Runs all beam tests with timing information:

```lisp
(run-all-beam-tests)
```

## Package Management

The project uses the `:hello-world` package. You can:

1. Switch to the package:
   ```lisp
   (in-package :hello-world)
   ```

2. Or use package prefixes from CL-USER:
   ```lisp
   (hello-world:with-test-beam (b :length 5.0) 
     (hello-world:calculate-deflection b 2.5))
   ```

## Using ASDF

For proper project management:

```lisp
;; Load the system definition
(asdf:load-asd "hello-world.asd")

;; Load the system
(ql:quickload :hello-world :force t)

;; Switch to the package
(in-package :hello-world)
```

## What We've Learned

1. **Common Lisp Packages**: Organizing code in namespaces
2. **ASDF System Definition**: Managing project dependencies
3. **Macros**: Creating domain-specific languages
4. **REPL-Driven Development**: Interactive refinement of code
5. **Beam Deflection Calculations**: Engineering applications in Lisp

## Key Common Lisp Concepts

- **REPL**: Read-Eval-Print Loop for interactive development
- **Packages**: Namespaces for organizing code
- **Macros**: Code that generates code at compile time
- **Structures**: Custom data types (like our beam structure)
- **ASDF**: Another System Definition Facility for project management

## Useful Commands

- Start SBCL with command history: `rlwrap sbcl`
- Exit SBCL: `(quit)` or Ctrl+D
- Switch packages: `(in-package :hello-world)`
- Return to default package: `(in-package :cl-user)`
- Force recompile after changes: `(ql:quickload :hello-world :force t)` 