(define (power base exponent)
  (cond ((not (and (integer? exponent) (>= exponent 0)))
         (error "exponent must be a nonnegative integer"))
        ((= exponent 0) 1)
        (else
         (let* ((half (power base (quotient exponent 2)))
                (square (* half half)))
           (if (even? exponent) square (* base square))))))

(let ((result (power 3 13)))
  (if (and (= result 1594323) (= (power 12 0) 1)
           (= (power -2 5) -32))
      (begin (display "3^13 = ") (display result) (newline))
      (error "test failed")))
