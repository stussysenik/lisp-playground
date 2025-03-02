docs ["Practical Common Lisp" Online Book and Course](https://gigamonkeys.com/book/) https://www.youtube.com/watch?v=-J_xL4IGhJA&list=PLE18841CABEA24090&ab_channel=MITOpenCourseWare

# Concepts

- REPL - read eval print loop
- SBCL interactive interpreter
- `quit`/`ctrl` + `d` to quit
- RLWRAP - adds arrow navigation + command history
- run with `rlwrap sbcl`
- SBCL `--disable-debugger` option
- it immediately terminate with error message and code
- WTF is Debian?
- ASDF (Another System Definition Facility)
- `ctrl` + `shift` + `v` for Live Markdown Preview
- `ctrl` + `k` + `v` for side by side preview
- `(in-package :my-project)`

# Concepts

- REPL - read eval print loop
- SBCL interactive interpreter
- `quit`/`ctrl` + `d` to quit
- RLWRAP - adds arrow navigation + command history
- SBCL `--disable-debugger` option
- it immediately terminate with error message and code
- WTF is Debian?

- run with `rlwrap sbcl`
- you have to add package to ASDF, load your project --> load the project --> enter it and then you can try hello
- after changing a file you have to force re-compile it (ql:quickload :my-project :force t)

- go back to :cl-user before quit (cause it's defined there)
- (in-package :cl-user)
- unicode support is also necessary

- use SLIME with Emacs
- ASDF is essentially a build system...

- `ctrl` + `o` to write out (save the file in nano) + `ENTER` + `ctrl` + `x` to exit nano


## Loading a Project

### Using Quicklisp

If you've placed or cloned your project in one of these directories:
- `~/common-lisp/`
- `~/.local/share/common-lisp/source/`
- `~/quicklisp/local-projects/`
You can load it directly with:

lisp
(ql:quickload :my-project)


### Manual Loading

If your project is in another location:

1. **Load the system definition**:
   ```lisp
   (asdf:load-asd "/path/to/my-project/my-project.asd")
   ```
   
2. **Load the project**:
   ```lisp
   (ql:quickload :my-project)
   ```

### Working with the Project in REPL

1. **Enter the package**:
   ```lisp
   (in-package :my-project)
   ```

2. **Compile and load individual files** (if needed):
   ```lisp
   (load "/path/to/my-project/src/file.lisp")
   ```

### Alternative: Register with ASDF

You can also register your project directory with ASDF:
lisp
(pushnew "/path/to/project/" asdf:central-registry :test #'equal)


Then load it with:
lisp
(ql:quickload :my-project)

```

You can copy this entire block and paste it into your README.md file, replacing the existing content. The formatting should work correctly with proper Markdown syntax for code blocks and headings.

# Another Package Error

You're encountering a similar issue - now SBCL can't find the SB-POSIX package. Let's try a different approach that doesn't rely on packages that aren't loaded at startup.

## Fix Your .sbclrc File

Edit your `.sbclrc` file again with:

```bash
nano ~/.sbclrc
```

And replace the contents with:

```lisp:~/.sbclrc
;;; The following lines added by ql:add-to-init-file:
#-quicklisp
(let ((quicklisp-init (merge-pathnames "quicklisp/setup.lisp"
                                      (user-homedir-pathname))))
  (when (probe-file quicklisp-init)
    (load quicklisp-init)))
```

This removes our attempted fix completely. Instead, let's fix the issue at the shell level.

## Set the Environment Variable in Your Shell

Add this line to your `~/.bashrc` or `~/.zshrc` file:

```bash
# Set XDG_DATA_DIRS with absolute paths only
export XDG_DATA_DIRS="/usr/local/share:/usr/share:$HOME/.local/share"
```

Then reload your shell configuration:

```bash
source ~/.bashrc  # or source ~/.zshrc
```

## For Your Current Session

For your current terminal session, run:

```bash
export XDG_DATA_DIRS="/usr/local/share:/usr/share:$HOME/.local/share"
```

Then try starting SBCL again:

```bash
rlwrap sbcl
```

This approach sets the environment variable at the shell level before SBCL even starts, avoiding the need to modify it from within SBCL's initialization process.
