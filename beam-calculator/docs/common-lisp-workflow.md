# Common Lisp Project Workflow

This guide covers the standard workflow for creating and developing Common Lisp projects.

## Creating a New Project

```lisp
;; In SBCL REPL
(ql:quickload "cl-project")  ;; Load the project creation tool
(cl-project:make-project #P"~/quicklisp/local-projects/my-new-project/")
```

This creates a complete project structure in the Quicklisp local-projects directory.

## Project Structure

A typical project includes:
- `my-new-project.asd` - System definition file
- `src/` - Source code directory
- `tests/` - Test files directory
- `README.markdown` - Documentation

## Loading Your Project

```lisp
;; Start SBCL
(ql:quickload :my-new-project)  ;; Load your project
(in-package :my-new-project)    ;; Switch to your package
```

## Development Cycle

1. Edit your source files
2. Reload with `(ql:quickload :my-new-project :force t)`
3. Test your changes

## Running Tests

```lisp
(ql:quickload :my-new-project/tests)
(my-new-project/tests:run-tests)
```

## Tips

- Place projects in `~/quicklisp/local-projects/` for automatic discovery
- Use `(in-package :your-package)` to access your functions directly
- Use version control (Git) to track changes
- Add dependencies in your .asd file with `:depends-on` 