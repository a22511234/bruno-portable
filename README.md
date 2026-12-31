# Bruno 4.4.0 (macOS arm64) — 免管理員權限版

從官方安裝檔 `bruno_4.4.0_arm64_mac.pkg` 解出的 `Bruno.app`，壓縮後切成多個小於 50 MB 的檔案（GitHub 單檔上限 100 MB），方便用 Git 傳到別台電腦。

- 原始 pkg 有 Apple 正式簽章與公證（Developer ID: Anoop MD, W7LPPWA48L）
- pkg 內**沒有** preinstall / postinstall 腳本，只是把 `Bruno.app` 放進 `/Applications`，所以直接使用解出的 app 效果等同正常安裝
- `Bruno.app` 保留原始程式簽章，不需重新簽章
- **只支援 Apple Silicon（M1/M2/M3/M4…）Mac**

## 檔案結構

```
.
├── parts/                 # Bruno.zip 分割檔
│   ├── Bruno.zip.part-aa
│   ├── Bruno.zip.part-ab
│   └── ...
├── Bruno.zip.sha256       # 完整 zip 的校驗碼
├── restore.sh             # 一鍵還原腳本
└── README.md
```

## 還原成 Bruno.app（另一台電腦）

### 方法 A：一鍵腳本（推薦）

```bash
git clone <這個 repo 的網址> bruno-portable
cd bruno-portable
bash restore.sh
```

會安裝到 `~/Applications/Bruno.app`（使用者自己的應用程式資料夾，**不需要管理員權限**）。
要裝到別的地方：`bash restore.sh ~/Desktop`

> 沒有 git？在 GitHub 頁面按 **Code → Download ZIP**，解壓縮後在終端機進入該資料夾執行 `bash restore.sh`。

### 方法 B：手動指令

```bash
cd bruno-portable

# 1. 合併分割檔
cat parts/Bruno.zip.part-* > Bruno.zip

# 2. 驗證完整性（應顯示 Bruno.zip: OK）
shasum -a 256 -c Bruno.zip.sha256

# 3. 解壓縮（務必用 ditto，不要用 unzip，才能保留簽章與 symlink）
mkdir -p ~/Applications
ditto -x -k Bruno.zip ~/Applications/

# 4. 移除下載隔離屬性
xattr -dr com.apple.quarantine ~/Applications/Bruno.app

# 5. 開啟
open ~/Applications/Bruno.app
```

## 常見問題

**Q：開啟時出現「無法打開，因為來自未識別的開發者」？**
在 Finder 對 Bruno.app 按右鍵 → 打開；或執行 `xattr -dr com.apple.quarantine ~/Applications/Bruno.app`。

**Q：出現「已損毀」？**
通常是用 `unzip` 或 Finder 解壓縮導致 symlink 損壞。請刪掉後改用 `ditto -x -k` 重新解壓。

**Q：如何更新？**
Bruno 內建自動更新，在 `~/Applications` 下通常不需要管理員權限即可更新。

## 自己重新製作（給維護者）

```bash
pkgutil --expand-full bruno_x.y.z_arm64_mac.pkg expanded
ditto -c -k --sequesterRsrc --keepParent expanded/com.usebruno.app.pkg/Payload/Bruno.app Bruno.zip
shasum -a 256 Bruno.zip > Bruno.zip.sha256
mkdir -p parts && split -b 45m Bruno.zip parts/Bruno.zip.part-
rm Bruno.zip
```

## 授權

Bruno 為 MIT 授權開源軟體：https://github.com/usebruno/bruno
