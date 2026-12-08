# Disable ZUI CABL

A KernelSU / Magisk module for the Lenovo TB323FU. It stops ZUI from re-enabling CABL, which is what causes the backlight pumping and the contrast and color shifts seen while playing video or switching apps.

适用于联想 TB323FU 的 KernelSU / Magisk 模块，用来阻止 ZUI 反复重新开启 CABL。播放视频、切换应用时的背光抽动，以及随之而来的对比度、色彩跳变，都是它造成的。

## 适用版本 / Tested build

| 项目 / Item | 值 / Value |
| --- | --- |
| 机型 / Device | Lenovo TB323FU (`ro.product.model` = `TB323FU`) |
| 系统 / OS | ZUXOS 2.5.10.055 |
| Android | 17 (API 37) |
| 构建号 / Build | `TB323FU_CN_OPEN_USER_Q00037.0_A17_ZUXOS_2.5.10.055_ST_261102` |
| 指纹 / Fingerprint | `Lenovo/TB323FU_PRC/TB323FU:17/CQ2A.260712.001/ZUXOS_2.5.10.055_261102_PRC:user/release-keys` |
| 模块版本 / Module | v3.2 (versionCode 5) |
| 运行环境 / Root | KernelSU (已实测 / tested), Magisk (未验证 / untested) |

Verified on the build above only. Other ZUXOS builds for the same device can be tried; the module checks whether `/vendor/bin/init.qcom.cabl.sh` and `/vendor/bin/init.qcom.cabl.off.sh` are present and writes `bind FAILED` to the log when they are not, without touching anything else.

只在上表这一个构建上验证过。同机型的其它 ZUXOS 版本可以尝试，但需要自己确认结果；模块开机时会检查那两个脚本是否在位，对不上就在日志里写 `bind FAILED`，不会改动其它内容。

## 安装 / Install

1. 下载 Releases 里的 `Disable_ZUI_CABL_v3.2.zip`，在 KernelSU 或 Magisk 管理器里选择「从本地安装」；
2. 重启。

Download the zip from [Releases](../../releases) and install it with the KernelSU or Magisk manager, then reboot.

## 验证 / Verify

```sh
head -3 /vendor/bin/init.qcom.cabl.sh   # 应看到 #close cabl / expect "#close cabl"
mount | grep init.qcom.cabl             # 应看到一条 bind mount / expect one bind mount

logcat -c
setprop persist.sys.open.cabl off; sleep 1
setprop persist.sys.open.cabl on;  sleep 2
logcat -d -b all -v brief | grep -E "cabl:" | tail -4
```

最后一条应出现 `'cabl:off'`，不出现 `'cabl:on'`。播放一段视频再切几次应用，然后统计 `logcat -d -b all -v brief | grep -c "ABA activated CABL"`，计数不再增长就说明 CABL 没有被重新激活。

## 日志 / Logging

模块默认不向任何位置写日志，`/data/local/tmp` 下不会留下文件，开机时还会把旧版本残留的 `cabl_module.log` 删掉。

需要排查时，建一个空的 `debug` 文件再重启：

```sh
touch /data/adb/modules/disable_zui_cabl/debug
```

此时才会写入 `/data/local/tmp/cabl_module.log`。排查完删掉这个文件和 `debug`，下次开机日志文件会被清除。

## 原理 / How it works

ZUI 把属性当作命令通道，写给 init：

```text
on property:persist.sys.open.cabl=on   -> start cabl-on
on property:persist.sys.open.cabl=off  -> start cabl-off
```

`cabl-on` 执行 `/vendor/bin/init.qcom.cabl.sh`，内容是 `ppd "cabl:on"` 和 `ppd "cabl:set Medium"`；`cabl-off` 执行 `/vendor/bin/init.qcom.cabl.off.sh`，内容是 `ppd "cabl:off"`。

显示合成器 `vendor.qti.hardware.display.composer` 不读取这个属性，它只响应 `ppd` 发过去的 DPPS 命令。所以真正决定 CABL 开关的是这两个脚本，而不是属性值。

模块在开机早期把 `init.qcom.cabl.off.sh` 绑定挂载到 `init.qcom.cabl.sh` 上。此后无论谁把属性写成 `on`，实际执行的都是 `ppd "cabl:off"`。

两个文件都在 `/vendor`，SELinux 标签相同（`vendor_qti_init_shell_exec`），走的是 `cabl-off` 原本就在用的通道，不需要修改策略，也不需要往 `/data` 放可执行文件。

### 为什么不用自己的脚本 / Why not a custom script

把 `/data` 上的脚本 `chcon` 成 `vendor_qti_init_shell_exec` 再 bind 上去是不行的：init 执行时得到 `avc: denied { execute_no_trans }`，域转换没有发生，即使标签完全一致也一样。所以模块直接把 vendor 自己的 `cabl-off` 脚本挂到 `cabl-on` 的位置上，两个 inode 都是 `/vendor` 的，走既有通道。

Bind-mounting a script from `/data` over the vendor hook fails: init is denied `execute_no_trans` even after `chcon` to the correct type, because the domain transition does not happen for a `/data` inode. Mounting the vendor's own off-script over the on-script avoids the problem entirely.

## 已知行为 / Known behaviour

- `persist.sys.open.cabl` 可能长期停在 `on`。ZUI 会反复写这个属性，这不影响实际效果：每次写入都会变成一次 `cabl:off`。
- 系统更新如果改动了上面两个脚本的路径或内容，模块的开机自检会失败，日志里写 `bind FAILED`，届时需要重新适配。
- 模块只在开机时建立绑定，运行期间不反复写属性，也不改动 `/vendor`、`ro.*` 或重启显示合成器进程。
- 默认不写日志；只有手动创建 `debug` 文件时才会写，见上一节。

## 构建 / Build

需要 `zip`。产物输出到 `dist/`，文件名取自 `module/module.prop` 里的 `version`。

```sh
bash build.sh
```

## 卸载 / Uninstall

在管理器里卸载即可。`uninstall.sh` 会立即解除绑定并下发一次 `cabl:off`，不需要重启。

手动兜底：

```sh
umount /vendor/bin/init.qcom.cabl.sh
setprop persist.sys.open.cabl off
/vendor/bin/ppd "cabl:off"
```

## Credits / 致谢

- Gemini — early adb triage, found the direction
- DeepSeek — located the root cause, built the module
- Clok Much — reported the issue, verified the fix on device

## Disclaimer / 免责

刷机有风险，因使用本模块造成的任何后果由使用者自行承担。模块只做了两件事：开机时对 `/vendor/bin/init.qcom.cabl.sh` 做一次 bind mount，以及下发 `ppd "cabl:off"`。

Use at your own risk. The module only bind-mounts `/vendor/bin/init.qcom.cabl.sh` once per boot and sends `ppd "cabl:off"`.

## License

MIT，见 [LICENSE](LICENSE)。
