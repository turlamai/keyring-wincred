# keyring-wincred

[English](README.md) · **简体中文**

适配 Racket [keyring](https://github.com/samdphillips/racket-keyring) 接口的 Windows Credential Manager 后端。直接使用 Win32 FFI，不依赖外部可执行程序。

## 状态

开发预览版，已发布至 [Racket 软件包目录](https://pkgs.racket-lang.org/)。初版 CI 已通过，新增安全测试和产品迁移仍待验收。

## 安装

从包目录安装：`raco pkg install keyring-wincred`。

从源码安装，克隆仓库并进入根目录：

```sh
raco pkg install --auto --name keyring-wincred --link "$PWD"
raco test -p keyring-wincred
```

Windows PowerShell 下使用仓库绝对路径，例如 `"$($PWD.Path)"`。

## 使用

```racket
(require keyring (prefix-in win: keyring/backend/wincred))
(define kr (win:make-keyring #:namespace "example"))
(set-password! "service" "account" #"synthetic" #:keyring kr)
(get-password "service" "account" #:keyring kr)
(delete-password! "service" "account" #:keyring kr)
```

仅 Windows 支持凭据操作。不存在的凭据返回 #f，删除操作幂等，其他原生错误抛出 keyring 后端异常。支持最多 2560 字节的二进制凭据。命名空间、服务名和账户分别编码以保留大小写差异；命名空间并不是同一 Windows 用户下进程间的操作系统访问控制边界。

Booklight 和 PodLens 自行负责旧 DPAPI 凭据迁移；在读回验证和回滚测试通过前不得删除旧凭据。

[API 说明](docs/api.md) · [实施任务](https://github.com/turlamai/keyring-wincred/issues/1)

MIT，详见 LICENSE。
