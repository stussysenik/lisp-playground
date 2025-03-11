#!/bin/bash
rlwrap sbcl --load run.lisp --eval "(in-package :beam-calculator)" --eval "(run-tests)" --eval "(quit)" 