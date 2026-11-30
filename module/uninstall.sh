#!/system/bin/sh
# 卸载时立即恢复原状，不必等重启
umount /vendor/bin/init.qcom.cabl.sh 2>/dev/null
setprop persist.sys.open.cabl off
[ -x /vendor/bin/ppd ] && /vendor/bin/ppd "cabl:off" >/dev/null 2>&1
rm -f /data/local/tmp/cabl_module.log
