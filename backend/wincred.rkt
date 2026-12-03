#lang racket/base
(require ffi/unsafe racket/string keyring/interface)
(provide make-keyring)
(define-cstruct _credential
  ([flags _uint32] [type _uint32] [target _pointer] [comment _pointer]
   [last-written-low _uint32] [last-written-high _uint32]
   [blob-size _uint32] [blob _pointer] [persist _uint32]
   [attribute-count _uint32] [attributes _pointer] [alias _pointer]
   [username _pointer]))
(define (failure who code)
  (raise-backend-error who
    (case code [(5) "access denied"] [(1312) "credential store unavailable"]
      [else "credential operation failed"])
    'wincred (list (cons 'error-code code))))
(define (wide s)
  (define b (bytes-append (string->bytes/utf-8 s) #"\0"))
  ;; Encode directly as UTF-16LE using Racket's converter.
  (define cv (bytes-open-converter "UTF-8" "UTF-16LE"))
  (dynamic-wind void
    (lambda ()
      (define-values (encoded consumed status) (bytes-convert cv b))
      (unless (and (= consumed (bytes-length b)) (eq? status 'complete))
        (error 'wincred "invalid target encoding"))
      encoded)
    (lambda () (bytes-close-converter cv))))
(define (hex-field s)
  (define digits "0123456789abcdef")
  (define b (string->bytes/utf-8 s))
  (list->string
   (for*/list ([v (in-bytes b)] [shift (in-list '(4 0))])
     (string-ref digits (bitwise-and #xf (arithmetic-shift v (- shift)))))))
(define (target ns service user)
  ;; Windows generic target names are case-insensitive. Encode UTF-8
  ;; bytes as lowercase hex to preserve case and field boundaries.
  (define s (string-append "racket-keyring:v1:"
                           (string-join (map hex-field (list ns service user)) ":")))
  (when (> (string-length s) 32767)
    (error 'wincred "credential target too long"))
  (wide s))
(struct wincred (namespace read write delete free)
  #:property prop:keyring
  (vector
   (lambda (kr service user)
     (define t (target (wincred-namespace kr) service user))
     (define slot (malloc _pointer 'atomic))
     (define ok ((wincred-read kr) t 1 0 slot))
     (cond
       [(zero? ok) (define code (saved-errno))
        (if (= code 1168) #f (failure 'get-password code))]
       [else
        (define p (ptr-ref slot _credential-pointer))
        (dynamic-wind void
          (lambda ()
            (define n (credential-blob-size p))
            (define b (make-bytes n))
            (unless (zero? n) (memcpy b (credential-blob p) n))
            b)
          (lambda () ((wincred-free kr) p)))]))
   (lambda (kr service user password)
     (when (> (bytes-length password) 2560)
       (error 'wincred "credential exceeds Windows size limit"))
     (define t (target (wincred-namespace kr) service user))
     (define tp (malloc (bytes-length t) 'atomic))
     (memcpy tp t (bytes-length t))
     (define blob (malloc (max 1 (bytes-length password)) 'atomic))
     (dynamic-wind
       void
       (lambda ()
         (memcpy blob password (bytes-length password))
         (define c (make-credential 0 1 tp #f 0 0
                                    (bytes-length password) blob 2 0 #f #f #f))
         (when (zero? ((wincred-write kr) c 0))
           (failure 'set-password! (saved-errno))))
       (lambda () (memset blob 0 (max 1 (bytes-length password))))))
   (lambda (kr service user)
     (define t (target (wincred-namespace kr) service user))
     (when (zero? ((wincred-delete kr) t 1 0))
       (define code (saved-errno))
       (unless (= code 1168) (failure 'delete-password! code))))))
(define (make-keyring #:namespace [namespace "default"])
  (unless (and (string? namespace) (positive? (string-length namespace)))
    (error 'make-keyring "namespace must be a nonempty string"))
  (unless (eq? (system-type 'os) 'windows)
    (raise-backend-load-error 'make-keyring "Windows required" 'wincred))
  (with-handlers ([exn:fail? (lambda (_)
                               (raise-backend-load-error 'make-keyring
                                "Windows Credential Manager API unavailable" 'wincred))])
    (define lib (ffi-lib "Advapi32"))
    (wincred namespace
      (get-ffi-obj "CredReadW" lib (_fun #:abi 'stdcall #:save-errno 'windows _bytes _uint32 _uint32 _pointer -> _int))
      (get-ffi-obj "CredWriteW" lib (_fun #:abi 'stdcall #:save-errno 'windows _credential-pointer _uint32 -> _int))
      (get-ffi-obj "CredDeleteW" lib (_fun #:abi 'stdcall #:save-errno 'windows _bytes _uint32 _uint32 -> _int))
      (get-ffi-obj "CredFree" lib (_fun #:abi 'stdcall _pointer -> _void)))))
