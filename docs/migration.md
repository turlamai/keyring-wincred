# DPAPI migration qualification

Source reviewed: Booklight racket/booklight/secure-store.rkt and PodLens racket/core/secrets.rkt.

## Booklight

The current Windows store uses a single api-key.dpapi file per config directory, ignoring service/account. The new adapter must isolate config profiles as well as service/account; never import the same legacy blob into arbitrary accounts. Use the known provider identity from the settings layer. Preserve the memory-store test override. Distinguish missing credentials from native vault failures. Do not silently fall back to plaintext when migration or native access fails.

## PodLens

The existing configuration records a backend and opaque key reference. Add a wincred backend identifier, preserve the same reference, and retain explicit DPAPI reads for legacy configurations. Update the backend metadata only after successful native write and byte-for-byte readback. The old DPAPI blob stays intact until that metadata update is durable. A failed migration must leave the old reference and backend usable. Avoid a fallback that resurrects an older value after an explicit deletion.

## Qualification

Use temporary profiles and synthetic secrets, not user credentials. Exercise missing legacy data, successful copy/readback, native failure, readback mismatch, metadata write failure, restart, replacement and explicit deletion. Assert no plaintext fallback on Windows migration failure and no secret values in diagnostic logs. Check rollback while the original encrypted data still exists. Test the packaged Windows application, not merely a standalone Racket module.

This is a product-owned migration contract, not a migration implementation. Neither product has been changed by this document.
