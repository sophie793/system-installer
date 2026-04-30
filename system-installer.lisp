;;; Copyright (C) 2026 by Avishek Gorai
;;;
;;; system-installer is free software: you can redistribute it and/or modify
;;; it under the terms of the GNU General Public License as published by
;;; the Free Software Foundation, either version 3 of the License, or
;;; (at your option) any later version.
;;;
;;; system-installer is distributed in the hope that it will be useful,
;;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with system-installer.  If not, see <https://www.gnu.org/licenses/>.

(in-package system-installer)

(defclass source-information ()
    ((version-control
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

(defun install (system)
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
      (git (legit:git-clone (url source-info))))))

(defun search-system (name)
  "If system is found, returns the system or else returns nil."
  (gethash name *software-sources*))

(defmacro add-software-source (name url &key (version-control (quote git)) description)
  "Adds a source to software source table."
  `(setf (gethash (quote ,name) *software-sources*)
         (make-instance (quote source-information)
                        :version-control (quote ,version-control)
                        :url ,url
                        :description ,description)))

(defmacro remove-software-source (name)
  "Removes a source from source table."
  `(remhash (quote ,name) *software-sources*))
