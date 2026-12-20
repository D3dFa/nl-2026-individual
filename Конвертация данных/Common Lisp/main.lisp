(defun trim-space (s)
  (string-trim '(#\Space #\Tab #\Return) s))

(defun read-properties (path)
  (with-open-file (input path :direction :input :external-format :utf-8)
    (loop for raw = (read-line input nil nil)
          for line = (when raw (trim-space raw))
          while raw
          unless (or (zerop (length line))
                     (char= (char line 0) #\#)
                     (char= (char line 0) #\;))
          collect
          (let ((separator (position #\= line)))
            (unless separator (error "Invalid property: ~A" line))
            (let ((key (trim-space (subseq line 0 separator)))
                  (value (trim-space (subseq line (1+ separator)))))
              (when (zerop (length key)) (error "Empty property key"))
              (cons key value))))))

(let ((args (cdr sb-ext:*posix-argv*)))
  (unless (= (length args) 2)
    (format *error-output* "Usage: main.lisp INPUT OUTPUT~%")
    (sb-ext:exit :code 1))
  (destructuring-bind (input output) args
    (let ((data (read-properties input))
          (*print-pretty* nil))
      (with-open-file (out output :direction :output
                           :if-exists :supersede :if-does-not-exist :create
                           :external-format :utf-8)
        (prin1 data out)
        (terpri out)))))
