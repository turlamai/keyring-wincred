# Initial backend
Require keyring and (prefix-in win: keyring/backend/wincred).
Use (win:make-keyring #:namespace "application") as the #:keyring
argument to get-password, set-password! and delete-password!.
The backend stores generic credentials per Windows user, with local-machine
persistence and length-prefixed application/service/user targets. Missing
credentials return #f; deletion is idempotent. Other native errors are raised
without credential values. Non-Windows construction fails explicitly.
This is an initial unqualified implementation: Windows CI, error-path tests,
documentation and downstream migration remain pending.
