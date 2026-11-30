# Changelog

## v3.1 — 2026-12-01

- 文档：中英双语描述、适用版本表、致谢。
- 相对 v3.0 没有功能改动。

## v3.0 — 2026-12-01

- 把 `/vendor/bin/init.qcom.cabl.off.sh` 绑定挂载到 `/vendor/bin/init.qcom.cabl.sh`，任何一次 CABL 重新激活都会变成 `ppd "cabl:off"`。
- `service.sh` 在开机后复查绑定，并补发一次 `cabl:off`。

## v2.0

- 尝试用 `/data` 上的 stub 替换 `cabl-on`。失败：init 执行时被拒（`execute_no_trans`）。

## v1.0

- 开机后 `setprop persist.sys.open.cabl off` + `ppd "cabl:off"`。ZUI 会在下一次场景切换时把 CABL 打开。
