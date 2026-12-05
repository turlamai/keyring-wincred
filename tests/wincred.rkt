#lang racket/base
(module+ test
  (module config info
    ;; Catalog runs raco test --drdr. Permit exactly the diagnostic
    ;; emitted by the expected non-Windows constructor exception.
    (define ignore-stderr #rx"^keyring: make-keyring: Windows required;\r?\n  backend: wincred\r?\n  error-category: backend-load-error\r?\n$"))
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
    (check-exn keyring-backend-load-error? (lambda () (wc:make-keyring))))
)
