# Common Lisp Setup Guide

This document captures key learnings and solutions from setting up a Common Lisp development environment.

## Installation

### Installing SBCL

```bash
# Install Steel Bank Common Lisp
sudo apt-get install sbcl

# Install rlwrap for better REPL experience
sudo apt-get install rlwrap
```

### Installing Quicklisp

```lisp
# Load the Quicklisp installer
(load "/usr/share/common-lisp/source/quicklisp/quicklisp.lisp")

# Run the Quicklisp installer
(quicklisp-quickstart:install)

# Add Quicklisp to SBCL initialization
(ql:add-to-init-file)
```

## Common Issues

### XDG_DATA_DIRS Error

**Symptom**: When starting SBCL, you see an error like:
```
In (UIOP/FILESYSTEM:GETENV-PATHNAMES "XDG_DATA_DIRS"), invalid pathname #P"./share/": Expected an absolute pathname
```

**Cause**: The XDG_DATA_DIRS environment variable contains a relative path when it should only contain absolute paths.

**Solution**:
1. Add this line to your ~/.bashrc file:
   ```bash
   export XDG_DATA_DIRS="/usr/local/share:/usr/share"
   ```

2. Apply the changes:
   ```bash
   source ~/.bashrc
   ```

3. Verify the fix:
   ```bash
   echo $XDG_DATA_DIRS
   # Should show: /usr/local/share:/usr/share
   ```

### Debugger Navigation

- To exit the debugger: Type the number of the restart option (usually `3` or similar)
- To exit SBCL: `(quit)` or `(sb-ext:exit)`
- If stuck in nested debuggers: Use Ctrl+C to interrupt, then select the appropriate restart

## Project Management

### Creating a New Project

```lisp
# Load the project creation tool
(ql:quickload "cl-project")

# Create a new project
(cl-project:make-project #P"~/quicklisp/local-projects/my-project/")
```

### Project Structure

A typical project includes:
- `my-project.asd` - System definition file
- `src/` - Source code directory
- `tests/` - Test files directory
- `README.markdown` - Documentation

### Loading a Project

```lisp
# If in standard locations (~/quicklisp/local-projects/, etc.)
(ql:quickload :my-project)

# If elsewhere
(pushnew #P"/path/to/my-project/" asdf:*central-registry* :test #'equal)
(ql:quickload :my-project)
```

### Development Workflow

1. Edit source files
2. Reload the project: `(ql:quickload :my-project :force t)`
3. Test changes
4. Repeat

## SBCL Command-Line Options

- `--disable-debugger`: Prevents the interactive debugger from being invoked when errors occur
- `--load file.lisp`: Loads the specified file on startup
- `--eval '(expression)'`: Evaluates the given expression on startup

## Useful Commands

### In the Shell

```bash
# Start SBCL with improved REPL
rlwrap sbcl

# Start SBCL and load a file
rlwrap sbcl --load my-file.lisp

# Start SBCL without debugger
rlwrap sbcl --disable-debugger
```

### In SBCL

```lisp
# Load a library
(ql:quickload "alexandria")

# Enter a package
(in-package :my-package)

# Load a file
(load "path/to/file.lisp")

# Print to console
(format t "Hello, ~A!~%" "World")

# Exit SBCL
(quit)
```

## Standard Directories

Quicklisp and ASDF automatically search these directories:
- `~/common-lisp/`
- `~/.local/share/common-lisp/source/`
- `~/quicklisp/local-projects/`

Place your projects in one of these directories to avoid having to register them with ASDF. 