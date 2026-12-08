#!/system/bin/sh
# Disable ZUI CABL
# 开机后再补一次 bind（防止被其它模块的 overlay 盖住），然后强制一次 cabl:off。
# 默认不写任何日志。
MODDIR=${0%/*}
ON=/vendor/bin/init.qcom.cabl.sh
OFF=/vendor/bin/init.qcom.cabl.off.sh
LOG=/data/local/tmp/cabl_module.log

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 1; done
sleep 3

if ! grep -q "close cabl" "$ON" 2>/dev/null; then
    mount --bind "$OFF" "$ON" 2>/dev/null
fi

if ! grep -q "close cabl" "$ON" 2>/dev/null; then
    setsid sh -c 'while :; do [ "$(getprop persist.sys.open.cabl)" = on ] && setprop persist.sys.open.cabl off; sleep 1; done' >/dev/null 2>&1 &
fi

setprop persist.sys.open.cabl off
[ -x /vendor/bin/ppd ] && /vendor/bin/ppd "cabl:off" >/dev/null 2>&1

if [ -f "$MODDIR/debug" ]; then
    echo "$(date '+%m-%d %H:%M:%S') done prop=$(getprop persist.sys.open.cabl)" >>"$LOG"
fi
