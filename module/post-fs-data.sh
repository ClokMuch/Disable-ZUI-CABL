#!/system/bin/sh
# Disable ZUI CABL
# 让 vendor 的 cabl-on 钩子执行 vendor 的 cabl-off 脚本。
# 默认不写任何日志；需要排查时在模块目录建一个 debug 文件。
MODDIR=${0%/*}
ON=/vendor/bin/init.qcom.cabl.sh
OFF=/vendor/bin/init.qcom.cabl.off.sh
LOG=/data/local/tmp/cabl_module.log

# 没开 debug 时，顺手清掉旧版本留下的日志文件
[ -f "$MODDIR/debug" ] || rm -f "$LOG"

[ -f "$ON" ] && [ -f "$OFF" ] || exit 0
grep -q "close cabl" "$ON" 2>/dev/null && exit 0

mount --bind "$OFF" "$ON" 2>/dev/null

if [ -f "$MODDIR/debug" ]; then
    if grep -q "close cabl" "$ON" 2>/dev/null; then
        echo "$(date '+%m-%d %H:%M:%S') bind ok (post-fs-data)" >>"$LOG"
    else
        echo "$(date '+%m-%d %H:%M:%S') bind FAILED (post-fs-data)" >>"$LOG"
    fi
fi
