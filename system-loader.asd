(asdf:defsystem system-loader
  :description "Loads ASDF systems and their dependencies."
  :author "Avishek Gorai"
  :mailto "avishekgorai@myyahoo.com"
  :license "GPL-v3.0-or-later"
  :version "0.1.0"
  :serial t
  :depends-on (legit)
  :components ((:file "system-loader")))
