#!/bin/bash
rlwrap sbcl --load utils/run-navier-stokes.lisp --eval "(in-package :navier-stokes)" --eval "(lid-driven-cavity-example)" 