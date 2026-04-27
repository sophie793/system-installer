(defpackage system-loader
    (:use common-lisp)
    (:export *software-sources*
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
      :documentation "Source location.")
     (description
      :initarg :description
      :documentation "Description of the software."))
    (:documentation "Source location."))

(defmethod print-object ((object source-information) stream)
  "Printing for source information."
  (print-unreadable-object (object stream :type t)
    (format stream "~A" (name object))))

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

(defvar *software-sources* (make-hash-table)
  "Source information.")

(defun system-load (system-name)
  "Loads a system."
  (cond ((null system) nil)
        (t (mapcar (function asdf:load-system)
                   (asdf:system-depends-on system))
           (get-source system-name)
           (asdf:load-system system-name))))

(defun get-source (system)
  "Get source of the system."
  (let* ((source-info (gethash system *software-sources*))
        (backend (version-control source-info)))
    (case backend
      (git (legit:git-clone (url source-info)))
      (mercurial nil))))

(defun check-updates ()
  "Checks for updates."
  (quote (check updates called)))

(defun search-system (name)
  "Returns the system, if found else returns nil."
  (gethash name *software-sources*))

(defmacro add-software-source (name url &key (version-control (quote git)) description)
  `(setf (gethash (quote ,name) *software-sources*)
         (make-instance (quote source-information)
                        :name (quote ,name)
                        :version-control (quote ,version-control)
                        :url ,url
                        :description ,description)))
