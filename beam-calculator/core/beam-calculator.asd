(defsystem "beam-calculator"
  :version "0.1.0"
  :description "A beam deflection calculator with macro utilities"
  :author "Your Name <your.email@example.com>"
  :license "MIT"
  :pathname "../src/"
  :components
  ((:file "package")
   (:file "beam" :depends-on ("package"))
   (:file "macros" :depends-on ("beam"))
   (:file "tests" :depends-on ("macros")))) 