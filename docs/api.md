# Backend API

Require keyring and (prefix-in win: keyring/backend/wincred).
Use (win:make-keyring #:namespace "application") as the #:keyring argument to get-password, set-password! and delete-password!.

Generic credentials use per-user local-machine persistence. Target names use versioned, colon-separated lowercase hexadecimal UTF-8 fields for namespace, service and account, avoiding Windows case-insensitive name collisions. This is logical separation, not an OS security boundary. Missing entries return #f; deletion is idempotent. Other native errors are raised without credential values. Non-Windows construction fails explicitly. Binary values are limited to 2560 bytes.

Initial CI passed. Updated namespace regression tests and downstream migration qualification remain pending. The development format is not a released storage contract.
