#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/../lib/common.sh"
. "$MODDIR/../lib/paths.sh"
. "$MODDIR/../lib/config_env.sh"

HIDE_LINEAGE_PROP_FILE="$MODDIR/hide_lineage.prop"

if [ "$(cfg_get "safemode" "0")" = "1" ]; then
    log_customrom "HIDE_LINEAGE" "Skipped — Safe Mode is on"
    exit 0
fi

if [ ! -f "$HIDE_LINEAGE_PROP_FILE" ]; then
    log_customrom "HIDE_LINEAGE" "No hide_lineage.prop found — nothing to spoof"
    exit 0
fi

ensure_dir "$JERRYMANAGER_DIR"
log_customrom "HIDE_LINEAGE" "Script started"

while IFS= read -r _hl_line || [ -n "$_hl_line" ]; do
    _hl_clean=$(echo "$_hl_line" | sed -E 's/^\[(.*)\]=\[(.*)\]$/\1=\2/')

    if [ -z "$_hl_clean" ] || echo "$_hl_clean" | grep -qE '^#'; then
        continue
    fi

    _hl_key=$(echo "$_hl_clean" | cut -d '=' -f1)
    _hl_value=$(echo "$_hl_clean" | cut -d '=' -f2-)

    if [ -z "$_hl_key" ]; then
        log_customrom "HIDE_LINEAGE" "SKIP malformed line: $_hl_line"
        continue
    fi

    case "$_hl_key" in
        init.svc.*|ro.boottime.*)
            log_customrom "HIDE_LINEAGE" "SKIP dynamic prop (not changeable): $_hl_key"
            continue
            ;;
        ro.crypto.state)
            log_customrom "HIDE_LINEAGE" "SKIP encryption state spoof: $_hl_key"
            continue
            ;;
        *)
            resetprop -n "$_hl_key" "$_hl_value" 2>/dev/null
            _hl_actual=$(resetprop "$_hl_key" 2>/dev/null)
            if [ "$_hl_actual" = "$_hl_value" ]; then
                log_customrom "HIDE_LINEAGE" "OK overridden: $_hl_key=$_hl_value"
            elif [ -z "$_hl_value" ]; then
                # Empty-value set can silently fail/no-op on some Android
                # versions — fall back to deleting the prop outright, which
                # achieves the same "not present" signal for detection.
                resetprop --delete "$_hl_key" 2>/dev/null
                resetprop -p --delete "$_hl_key" 2>/dev/null
                _hl_actual=$(resetprop "$_hl_key" 2>/dev/null)
                if [ -z "$_hl_actual" ]; then
                    log_customrom "HIDE_LINEAGE" "OK deleted (empty-set fallback): $_hl_key"
                else
                    log_customrom "HIDE_LINEAGE" "WARN failed to override or delete: $_hl_key (current: $_hl_actual)"
                fi
            else
                log_customrom "HIDE_LINEAGE" "WARN failed to override: $_hl_key (current: $_hl_actual)"
            fi
            ;;
    esac
done < "$HIDE_LINEAGE_PROP_FILE"

resetprop -c >/dev/null 2>&1 || true

unset _hl_line _hl_clean _hl_key _hl_value _hl_actual
log_customrom "HIDE_LINEAGE" "Done"
exit 0
