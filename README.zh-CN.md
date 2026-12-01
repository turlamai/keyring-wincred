# keyring-wincred

[English](README.md) · **中文**

计划中的 Windows Credential Manager 后端，接入现有 [Racket keyring]
接口。此仓库先记录范围，可运行的包待开发。

## 范围

首版支持当前用户凭据的读取、写入和删除、应用命名空间，以及存储不可用或访问被拒
时的明确错误。[Booklight] 和 [PodLens] 是首批接入候选。两者现有的
DPAPI 凭据由各产品自己的迁移流程继续读取。

macOS Keychain 和 Linux Secret Service 沿用 keyring 现有后端。账号恢复、
云端密钥服务、签名密钥托管和迁移界面由调用方负责。

## 许可证

[MIT](LICENSE)

[Racket keyring]: https://github.com/samdphillips/racket-keyring
[Booklight]: https://github.com/turlamai/booklight/blob/main/racket/booklight/secure-store.rkt
[PodLens]: https://github.com/turlamai/podlens/blob/main/racket/core/secrets.rkt
