#lang racket/base
(require rackunit keyring (prefix-in wc: "../backend/wincred.rkt"))
(if (eq? (system-type 'os) 'windows)
    (let* ([ns (format "ci-~a-~a" (current-inexact-milliseconds) (random 1000000))]
           [a (wc:make-keyring #:namespace ns)]
           [b (wc:make-keyring #:namespace (string-append ns "-other"))])
      (dynamic-wind
        void
        (lambda ()
          (check-false (get-password "service" "user" #:keyring a))
          (set-password! "service" "user" (bytes 0 255 42) #:keyring a)
          (check-equal? (get-password "service" "user" #:keyring a) (bytes 0 255 42))
          (check-false (get-password "service" "user" #:keyring b))
          (check-false (get-password "Service" "user" #:keyring a))
          (check-false (get-password "service" "User" #:keyring a))
          (check-false (get-password "service" "user" #:keyring
                                     (wc:make-keyring #:namespace (string-upcase ns))))
          (check-exn exn:fail? (lambda () (set-password! "service" "user" (make-bytes 2561) #:keyring a)))
          (check-equal? (get-password "service" "user" #:keyring a) (bytes 0 255 42))
          (set-password! "service" "user" #"replacement" #:keyring a)
          (check-equal? (get-password "service" "user" #:keyring a) #"replacement")
          (delete-password! "service" "user" #:keyring a)
          (check-false (get-password "service" "user" #:keyring a)))
        (lambda () (delete-password! "service" "user" #:keyring a)
                   (delete-password! "service" "user" #:keyring b))))
    (let ()
      ;; The upstream keyring error constructor logs expected failures.
      ;; Route only this deliberate negative test to a private logger,
      ;; leaving production diagnostics and Windows acceptance unchanged.
      (parameterize ([current-logger (make-logger 'wincred-negative-test)])
        (check-exn keyring-backend-load-error? (lambda () (wc:make-keyring))))))
