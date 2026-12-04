# Karl 的 macOS Nix 設定

本專案用 Snowfall Lib 組合 nix-darwin 與 Home Manager。修改系統套件或 Homebrew 設定時，從 [systems/aarch64-darwin](systems/aarch64-darwin) 找到主機；修改個人開發工具時，從 [homes/aarch64-darwin](homes/aarch64-darwin) 找到對應帳號。

在已啟用 flakes 的 Apple Silicon Mac 上，從 repo 根目錄執行：

```sh
nix eval .#darwinConfigurations --apply builtins.attrNames
nix flake check
nix build .#darwinConfigurations.m4.system --no-link
nix build '.#homeConfigurations."killtw@m4".activationPackage' --no-link
```

新增模組時先用 `git add <path>` 讓 flake 看得到檔案。選項名稱、型別與預設值可查 [Darwin 模組](modules/darwin) 和 [Home Manager 模組](modules/home)。

單次提交可用 `git -c core.hooksPath=.githooks commit` 啟用標題檢查。

## 容器與服務診斷

- Colima 的 Watchtower 使用 `com.centurylinklabs.watchtower.enable=true` 選取容器。用 `watchtower-status` 檢查 runtime 與標籤。
- Podman 使用 `io.containers.autoupdate=registry`。用 `podman-status` 確認 machine 與容器狀態。
- 切換 OrbStack 前先確認 Docker context 指向預期的引擎。可用 `docker context show` 查看目前選擇。
- Scrypted 的本機入口與日誌見 [Scrypted](modules/home/services/scrypted/README.md)。
