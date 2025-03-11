# Common Lisp Quickstart

## Create Project
```lisp
(ql:quickload "cl-project")
(cl-project:make-project #P"~/quicklisp/local-projects/my-project/")
```

## Load Project
```lisp
;; If in ~/quicklisp/local-projects/
(ql:quickload :my-project)

;; If elsewhere
(asdf:load-asd "/path/to/my-project.asd")
(ql:quickload :my-project)

;; Alternative: register with ASDF
(pushnew "/path/to/" asdf:*central-registry* :test #'equal)
(ql:quickload :my-project)
```

## Use Project
```lisp
(in-package :my-project)  ;; Enter package namespace
```

## Development Loop
1. Edit code
2. `(ql:quickload :my-project :force t)`
3. Test changes
4. Repeat

## Run Tests
```lisp
(ql:quickload :my-project/tests)
(my-project/tests:run-tests)
```

## Key Directories
- `~/common-lisp/`
- `~/.local/share/common-lisp/source/`
- `~/quicklisp/local-projects/` 