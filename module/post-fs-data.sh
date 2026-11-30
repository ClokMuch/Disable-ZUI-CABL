#!/system/bin/sh
# Disable ZUI CABL
# 让 vendor 的 cabl-on 钩子执行 vendor 的 cabl-off 脚本：
# ZUI 每次把 persist.sys.open.cabl 写成 on，实际下发的都是 ppd "cabl:off"。
MODDIR=${0%/*}
LOG=/data/local/tmp/cabl_module.log
ON=/vendor/bin/init.qcom.cabl.sh
OFF=/vendor/bin/init.qcom.cabl.off.sh

[ -f "$ON" ] && [ -f "$OFF" ] || exit 0

# 已经挂过了就别重复挂
if grep -q "close cabl" "$ON" 2>/dev/null; then
    exit 0
fi

mount --bind "$OFF" "$ON" 2>>"$LOG"

if grep -q "close cabl" "$ON" 2>/dev/null; then
    echo "$(date '+%m-%d %H:%M:%S') bind ok (post-fs-data)" >>"$LOG"
else
    echo "$(date '+%m-%d %H:%M:%S') bind FAILED (post-fs-data)" >>"$LOG"
fi
