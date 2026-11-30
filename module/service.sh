#!/system/bin/sh
# Disable ZUI CABL
# 开机后再补一次 bind（防止被其它模块的 overlay 盖住），然后强制一次 cabl:off。
MODDIR=${0%/*}
LOG=/data/local/tmp/cabl_module.log
ON=/vendor/bin/init.qcom.cabl.sh
OFF=/vendor/bin/init.qcom.cabl.off.sh
log() { echo "$(date '+%m-%d %H:%M:%S') $*" >>"$LOG"; }

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 1; done
sleep 3

if ! grep -q "close cabl" "$ON" 2>/dev/null; then
    mount --bind "$OFF" "$ON" 2>>"$LOG"
fi

if grep -q "close cabl" "$ON" 2>/dev/null; then
    log "bind ok (service)"
else
    log "bind FAILED (service) -> fallback watcher"
    setsid sh -c 'while :; do [ "$(getprop persist.sys.open.cabl)" = on ] && setprop persist.sys.open.cabl off; sleep 1; done' >/dev/null 2>&1 &
fi

setprop persist.sys.open.cabl off
[ -x /vendor/bin/ppd ] && /vendor/bin/ppd "cabl:off" >/dev/null 2>&1
sleep 1
log "done prop=$(getprop persist.sys.open.cabl)"
