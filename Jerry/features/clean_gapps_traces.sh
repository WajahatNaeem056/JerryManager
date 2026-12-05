#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/../lib/common.sh"
. "$MODDIR/../lib/paths.sh"
. "$MODDIR/../lib/config_env.sh"

if [ "$(cfg_get "safemode" "0")" = "1" ]; then
    log_customrom "CLEAN_GAPPS_TRACES" "Skipped — Safe Mode is on"
    exit 0
fi

ensure_dir "$JERRYMANAGER_DIR"

log_customrom "CLEAN_GAPPS_TRACES" "Cleanup started"

_cgt_dl_dir="/sdcard/Download"
if [ -d "$_cgt_dl_dir" ]; then
    log_customrom "CLEAN_GAPPS_TRACES" "Scanning $_cgt_dl_dir for install/action logs..."
    find "$_cgt_dl_dir" -maxdepth 1 -type f \( \
        -name "*_install_log_2*" -o \
        -name "*_action_log_2*" \
    \) 2>/dev/null | while IFS= read -r _cgt_f; do
        log_customrom "CLEAN_GAPPS_TRACES" "Deleted: $_cgt_f"
        rm -f "$_cgt_f"
    done
else
    log_customrom "CLEAN_GAPPS_TRACES" "Directory $_cgt_dl_dir not found, skipping..."
fi

_CGT_TARGETS="
/sdcard/Android/litegapps/litegapps_controller.log|file
/tmp/NikGapps|dir
/tmp/NikGapps/logfiles|dir
/tmp/NikGapps/addonscripts|dir
/tmp/NikGapps/logfiles/package_log|dir
/sdcard/NikGapps|dir
/tmp/recovery.log|file
/tmp/NikGapps.log|file
/tmp/Mount.log|file
/tmp/installation_size.log|file
/tmp/busybox.log|file
/tmp/Logs-*.tar.gz|file
/tmp/bitgapps_debug_logs_*.tar.gz|file
/sdcard/bitgapps_debug_logs_*.tar.gz|file
/system/etc/bitgapps_debug_logs_*.tar.gz|file
/sdcard/Download/*_install_log_2*|file
/sdcard/Download/*_action_log_2*|file
"

echo "$_CGT_TARGETS" | while IFS= read -r _cgt_line; do
    [ -z "$_cgt_line" ] && continue

    _cgt_path="${_cgt_line%|*}"
    _cgt_type="${_cgt_line#*|}"
    [ -z "$_cgt_path" ] && continue

    if echo "$_cgt_path" | grep -q '\*'; then
        _cgt_dir="${_cgt_path%/*}"
        _cgt_pattern="${_cgt_path##*/}"
        [ -d "$_cgt_dir" ] || continue
        find "$_cgt_dir" -maxdepth 1 -type f -name "$_cgt_pattern" 2>/dev/null | while IFS= read -r _cgt_match; do
            log_customrom "CLEAN_GAPPS_TRACES" "Deleting file: $_cgt_match"
            rm -f "$_cgt_match"
        done
    else
        if [ "$_cgt_type" = "file" ] && [ -f "$_cgt_path" ]; then
            log_customrom "CLEAN_GAPPS_TRACES" "Deleting file: $_cgt_path"
            rm -f "$_cgt_path"
        elif [ "$_cgt_type" = "dir" ] && [ -d "$_cgt_path" ]; then
            log_customrom "CLEAN_GAPPS_TRACES" "Deleting directory: $_cgt_path"
            rm -rf "$_cgt_path"
        fi
    fi
done

log_customrom "CLEAN_GAPPS_TRACES" "Cleanup complete"
exit 0
