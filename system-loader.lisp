(defpackage system-loader
  (:use common-lisp)
  (:export *sources*
           system-load)
  (:nicknames clsl sl)
  (:documentation "Loads ASDF systems and their dependencies."))

(in-package system-loader)

(defclass source-information ()
    ((name
      :initarg :name
      :documentation "Name of the system.")
     (version-control
      :initarg :version-control
      :initform (quote git)
      :documentation "Version control system used by the source.")
     (url
      :initarg :url
      :documentation "Source location."))
    (:documentation "Holds source information."))

(defmethod print-object ((object source-information) stream)
  "Printing for source information."
  (print-unreadable-object (object stream :type t)
    (format stream "~A" (name object))))

(defmacro define-source-information (name version-control url)
  `(make-instance (quote source-information)
                  :name ,name
                  :version-control ,version-control
                  :url ,url))

(defgeneric version-control (object)
  (:documentation "Returns the version control system used by the source."))

(defmethod version-control ((object source-information))
  (slot-value object (quote version-control)))

(defgeneric url (object)
  (:documentation "Returns URL of the object."))

(defmethod url ((object source-information))
  (slot-value object (quote url)))

(defgeneric name (object)
  (:documentation "Returns name of the object."))

(defmethod name ((object source-information))
  "Returns name of source information object."
  (slot-value object (quote name)))

(defvar *sources* (make-hash-table)
  "Source information.")

(load-sources-information)

(defun system-load (system)
  "Loads a system."
  (cond ((null system) nil)
        (t (mapcar (function load)
                   (asdf:system-depends-on system))
           (get-source system)
           (asdf:load-system system))))

(defun get-source (system)
  "Get source of the system."
  (let ((backend (version-control (gethash system *sources*))))
    (case backend
      (git nil)
      (mercurial nil))))

(defun load-sources-information ()
  "Fills up the source information hash table."
  (with-open-file (source-config-file (concatenate (uiop:getenv "XDG_CONFIG_HOME") "/common-lisp-system-loader/sources.lisp"))
    (mapcar (lambda (source-information)
              (let ((name (first source-information))
                    (version-control (second source-information))
                    (url (third source-information)))
                (setf (gethash name *sources*) (define-source-information name version-control url))))
            (read source-config-file))))

(defun check-updates ()
  "Checks for updates."
  (quote (check updates called)))

(defun get-source-config-file ()
  "Returns the pathname of the sources config file."
  (merge-pathnames
   "sources.lisp"
   (let ((path (uiop:getenv "XDG_CONFIG_HOME")))
     (cond ((null path) (uiop:native-namestring "~/.config/common-lisp-system-loader/"))
           (t (concatenate (quote string) path "/common-lisp-system-loader/"))))))
