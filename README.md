# POE2 国际服 Windows 插件包

这是一套固定版本的个人安装包，适用于 **Windows x64**。安装文件随 Git LFS 一起拉取，不用分别到四个项目重新下载。没有游戏客户端、账号数据、Cookie、角色或个人配置；不修改游戏本体。

| 文件 | 用途 | 来源 |
| --- | --- | --- |
| PoB2 Portable `v0.24.0` | 导入、编辑和测试 BD | [上游发行版](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/releases/tag/v0.24.0) |
| POBT `v0.12.0` | PoB2 简体中文界面，国际服市场 | [上游发行版](https://github.com/huacnlee/pobt/releases/tag/v0.12.0) |
| Exiled Exchange 2 `v0.16.3` | 国际服装备查价 | [上游发行版](https://github.com/Kvan7/Exiled-Exchange-2/releases/tag/v0.16.3) |
| NeverSink `0.10.4a` / Semi-Strict | 通货和掉落高亮 | [上游发行版](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2/releases/tag/0.10.4a) |

## 换电脑安装

用带 Git LFS 的 [Git for Windows](https://gitforwindows.org/)，并用有此私有仓库权限的 GitHub 账号登录。在 PowerShell 中运行：

```powershell
git lfs install
git clone https://github.com/JefferyCYH/poe2-windows-plugins.git
cd poe2-windows-plugins
git lfs pull
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
```

首次拉取约 **512 MiB**，使用 GitHub LFS 流量。如果仓库已在本地，先 `git pull --ff-only` 再 `git lfs pull`。加 `-VerifyOnly` 可只检查文件是否完整，不执行安装；安装脚本在修改任何应用前核对 [大小和 SHA-256](packages.json)，复用已有的标准位置安装，不覆盖现有设置或过滤器。

## 进游戏前

1. **抄 BD**：从开始菜单打开 **POBT - PoE2 中文版**，点「启动」再导入 BD 链接或代码。新安装默认 PoE2、简体中文、国际服；已有设置以原设置为准。
2. **通货高亮**：游戏内打开「选项 → Item Filter」，选择 **NeverSink-PoE2-Semi-Strict**。
3. **查价**：从开始菜单打开 **Exiled Exchange 2**，选当前玩的国际服赛季；进游戏后把鼠标停在装备上、按 **Ctrl+D**。工具默认使用英文，匹配英文游戏客户端。

随仓库保存的是固定快照；游戏大更新后请先核对插件、词条和过滤规则的兼容性。各包保留上游标识，许可见 [licenses/](licenses/)。
