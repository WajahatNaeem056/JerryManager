#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/../lib/common.sh"
. "$MODDIR/../lib/paths.sh"
. "$MODDIR/../lib/config_env.sh"

REMOVE_LINEAGE_PROPS_LOG="$CUSTOM_ROM_LOG_DIR/remove_lineage_props_detail.log"

_rlp_log() {
    _rlp_msg="$(date '+%Y-%m-%d %H:%M:%S') [REMOVE_LINEAGE_PROPS] $1"
    echo "$_rlp_msg"
    ensure_dir "$CUSTOM_ROM_LOG_DIR"
    echo "$_rlp_msg" >> "$REMOVE_LINEAGE_PROPS_LOG"
    unset _rlp_msg
}

if [ "$(cfg_get "safemode" "0")" = "1" ]; then
    _rlp_log "Skipped — Safe Mode is on"
    exit 0
fi

ensure_dir "$CUSTOM_ROM_LOG_DIR"

resetprop 2>/dev/null | grep -i lineage | while IFS= read -r _rlp_line; do
    _rlp_prop=${_rlp_line#*[}
    _rlp_prop=${_rlp_prop%%]*}
    [ -z "$_rlp_prop" ] && continue
    echo "$(date '+%F %T') DEL $_rlp_prop" >> "$REMOVE_LINEAGE_PROPS_LOG"
    resetprop -d "$_rlp_prop" 2>/dev/null
done

_rlp_log "Done"
exit 0
