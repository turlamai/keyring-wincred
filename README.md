# keyring-wincred

**English** · [简体中文](README.zh-CN.md)

Windows Credential Manager backend for Racket's [keyring](https://github.com/samdphillips/racket-keyring) interface. Native Win32 FFI; no external executable.

## Status

Implementation preview, published in the [Racket package
catalog](https://pkgs.racket-lang.org/). Initial CI passed; updated security
tests and product migration qualification remain pending.

## Install

From the catalog: `raco pkg install keyring-wincred`.

From source, clone this repository, enter its root, and run:

```sh
raco pkg install --auto --name keyring-wincred --link "$PWD"
raco test -p keyring-wincred
```

Use an absolute repository path on Windows PowerShell (e.g. `"$($PWD.Path)"`).

## Usage

```racket
(require keyring (prefix-in win: keyring/backend/wincred))
(define kr (win:make-keyring #:namespace "example"))
(set-password! "service" "account" #"synthetic" #:keyring kr)
(get-password "service" "account" #:keyring kr)
(delete-password! "service" "account" #:keyring kr)
```

Only Windows supports credential operations. Missing entries return #f; deletion is idempotent. Other native errors raise keyring backend errors. Credentials are binary, up to 2560 bytes. Namespace, service and account are encoded independently to preserve case-sensitive identity on Windows. Namespace separation is not an OS access-control boundary between processes running as the same user.

Legacy DPAPI migration is owned by Booklight and PodLens; do not remove old credentials before verified read-back and rollback testing.

[API notes](docs/api.md) · [Implementation tracker](https://github.com/turlamai/keyring-wincred/issues/1)

MIT — see LICENSE.
