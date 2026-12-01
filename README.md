# keyring-wincred

**English** · [中文](README.zh-CN.md)

A planned Racket backend for Windows Credential Manager, built to fit the
existing [Racket keyring] interface. This repository records the scope.
A runnable package is pending.

## Scope

The first implementation covers per-user credential read, write and delete,
application namespaces and clear errors for unavailable or denied access.
[Booklight] and [PodLens] are the first adoption candidates. Their existing
DPAPI-backed stores stay readable through product-owned migration paths.

Existing keyring backends cover macOS Keychain and Linux Secret Service.
Account recovery, cloud secret hosting, signing-key custody and migration UI
belong to the calling application.

## License

[MIT](LICENSE)

[Racket keyring]: https://github.com/samdphillips/racket-keyring
[Booklight]: https://github.com/turlamai/booklight/blob/main/racket/booklight/secure-store.rkt
[PodLens]: https://github.com/turlamai/podlens/blob/main/racket/core/secrets.rkt
