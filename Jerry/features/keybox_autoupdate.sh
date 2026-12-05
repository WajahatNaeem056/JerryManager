#!/system/bin/sh
# Auto keybox update (all backends): a few minutes after boot, then every 6h.
# A valid main keybox is never touched. If it is missing, invalid, revoked, expired (or softbanned):
#   1. install a new main keybox (Jerry catalog, or the user's custom keybox)
#   2. if that is not possible, fall back to a valid keybox from the RKP catalog
#   3. if nothing usable exists, keep the current keybox and retry soon
# While on an RKP fallback, the main keybox is picked up again as soon as it is valid.
MODDIR=${0%/*}
. "$MODDIR/../lib/common.sh"
. "$MODDIR/../lib/paths.sh"
. "$MODDIR/../lib/config_env.sh"
. "$MODDIR/../lib/urls.sh"
. "$MODDIR/../lib/keystore.sh"
. "$MODDIR/../lib/catalog.sh"
. "$MODDIR/../lib/toggle_seed.sh"

INTERVAL=21600      # regular check: 6h
RETRY_FAIL=1800     # no network / update failed: 30 min
RETRY_UNKNOWN=3600  # Google list unavailable: 1h

CACHE="$JERRYMANAGER_DIR/cache"
LOCK="$CACHE/keybox_auto.lock"
SNAP="$CACHE/keybox_auto_prev.xml"        # copy of the live keybox while it is being replaced
FALLBACK="$CACHE/keybox_fallback_rkp"     # RKP id installed as fallback (exists only while on fallback)

ka_log() { log "KEYBOX_AUTO" "$1"; }

# ---- single instance -------------------------------------------------------
ka_lock() {
    ensure_dir "$CACHE"
    if ! mkdir "$LOCK" 2>/dev/null; then
        _pid=$(cat "$LOCK/pid" 2>/dev/null)
        [ -n "$_pid" ] || { sleep 1; _pid=$(cat "$LOCK/pid" 2>/dev/null); }
        if [ -n "$_pid" ] && [ "$_pid" != "$$" ] && kill -0 "$_pid" 2>/dev/null \
           && tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null | grep -q keybox_autoupdate; then
            ka_log "Already running (pid $_pid)"
            exit 0
        fi
        rm -rf "$LOCK"                          # stale lock (reboot or crash)
        mkdir "$LOCK" 2>/dev/null || exit 0
    fi
    echo "$$" > "$LOCK/pid"
    trap 'rm -rf "$LOCK"' EXIT
    trap 'exit 0' TERM INT HUP
}

# ---- safe replace: snapshot, restore on failure -----------------------------
snap_take() {
    rm -f "$SNAP"
    [ -f "$KEYSTORE_KEYBOX" ] && cp "$KEYSTORE_KEYBOX" "$SNAP" 2>/dev/null
    return 0
}

# Back byte-for-byte via cat (same inode, owner and label as the live file)
snap_restore() {
    [ -s "$SNAP" ] || return 0
    cmp -s "$SNAP" "$KEYSTORE_KEYBOX" 2>/dev/null && return 0
    cat "$SNAP" > "$KEYSTORE_KEYBOX" 2>/dev/null && ka_log "Install failed — previous keybox restored"
    case "$KEYSTORE_BACKEND" in
        omk)    keystore_reload_keymint ;;
        teesim) _teesim_safe_edit "$KEYSTORE_SECURITY" _teesim_set_keybox_field ;;
    esac
    return 0
}

# ---- checks -----------------------------------------------------------------
# Live keybox is usable: valid file, not expired, not revoked (list unreachable != revoked)
live_ok() {
    keystore_validate_keybox "$KEYSTORE_KEYBOX" >/dev/null 2>&1 || return 1
    keybox_is_expired "$KEYSTORE_KEYBOX" && return 1
    keybox_revocation_check "$KEYSTORE_KEYBOX" >/dev/null 2>&1
    [ "$?" != "0" ]
}

# Why the live keybox needs replacing -> NEED (empty = fine). REV: 0 revoked, 1 clean, 2 list unavailable.
need_check() {
    NEED=""; REV=""
    [ -f "$KEYSTORE_KEYBOX" ] || { NEED=missing; return 0; }
    keystore_validate_keybox "$KEYSTORE_KEYBOX" >/dev/null 2>&1 || { NEED=invalid; return 0; }
    keybox_revocation_check "$KEYSTORE_KEYBOX" >/dev/null 2>&1; REV=$?
    if [ "$REV" = "0" ]; then NEED=revoked
    elif keybox_is_expired "$KEYSTORE_KEYBOX"; then NEED=expired
    elif keybox_softban_replaceable "$KEYSTORE_KEYBOX"; then NEED=softbanned
    fi
    return 0
}

# Keep the shown status honest even when the replacement fails; "unknown" never changes it
record_status() {
    case "$1" in
        revoked) cfg_set keybox_valid "No" ;;
        expired) [ "$(cfg_get keybox_valid "")" = "No" ] || cfg_set keybox_valid "Expired" ;;
    esac
}

# ---- replacement sources ----------------------------------------------------
# 1) Main keybox: Jerry catalog, or the user's custom keybox (keybox.sh refuses expired/revoked ones in auto mode)
install_main() {
    KEYBOX_AUTO=1 sh "$MODDIR/keybox.sh" >/dev/null 2>&1 \
        && keystore_validate_keybox "$KEYSTORE_KEYBOX" >/dev/null 2>&1
}

# 2) Fallback: first usable keybox of the RKP catalog, newest expiry first. An unusable one is rolled back.
install_rkp() {
    _list="$CACHE/keybox_auto_rkp.lst"
    sh "$MODDIR/rkp_catalog.sh" list 2>/dev/null | head -n 8 > "$_list"
    if [ ! -s "$_list" ]; then
        rm -f "$_list"
        ka_log "RKP fallback: no keybox available in catalog"
        return 1
    fi
    while IFS='|' read -r _id _; do
        [ -n "$_id" ] || continue
        if sh "$MODDIR/rkp_catalog.sh" install "$_id" >/dev/null 2>&1 && live_ok; then
            echo "$_id" > "$FALLBACK"
            ka_log "Main keybox unavailable — RKP keybox $_id installed as fallback"
            rm -f "$_list"
            return 0
        fi
        ka_log "RKP keybox $_id not usable, trying next"
        snap_restore
    done < "$_list"
    rm -f "$_list"
    return 1
}

# Main first, RKP only when no valid main keybox is available. The softbanned keybox is still valid: no fallback.
replace_keybox() {
    snap_take
    if install_main; then
        rm -f "$FALLBACK" "$SNAP"
        return 0
    fi
    snap_restore
    if [ "$1" != "softbanned" ] && install_rkp; then
        rm -f "$SNAP"
        keybox_revocation_check "$KEYSTORE_KEYBOX" >/dev/null 2>&1
        [ "$?" = "1" ] && cfg_set keybox_valid "Yes"
        return 0
    fi
    snap_restore
    rm -f "$SNAP"
    return 1
}

# On an RKP fallback installed by this script: return to main once a valid one exists.
# If the user changed the keybox meanwhile, only the marker is dropped.
back_to_main() {
    [ -f "$FALLBACK" ] || return 0
    _id=$(cat "$FALLBACK" 2>/dev/null)
    if [ -z "$_id" ] || ! grep -q "RKP-KEYBOX:$_id " "$KEYSTORE_KEYBOX" 2>/dev/null; then
        rm -f "$FALLBACK"
        return 0
    fi
    snap_take
    if install_main; then
        rm -f "$FALLBACK"
        ka_log "Main keybox available again — switched back from RKP $_id"
    else
        snap_restore
    fi
    rm -f "$SNAP"
}

# ---- one check cycle; sets SLEEP for the next one ---------------------------
cycle() {
    SLEEP="$INTERVAL"
    _feature_enabled toggle_auto_keybox_update || return 0
    resolve_keystore_backend
    [ "$KEYSTORE_BACKEND" != "none" ] || return 0
    if ! check_network; then
        ka_log "No network — checking again in 30 min"
        SLEEP="$RETRY_FAIL"
        return 0
    fi

    need_check
    if [ -n "$NEED" ]; then
        record_status "$NEED"
        ka_log "Keybox $NEED — installing a new one"
        if replace_keybox "$NEED"; then
            ka_log "Keybox updated"
        else
            ka_log "Update failed, will retry in 30 min"
            SLEEP="$RETRY_FAIL"
        fi
    elif [ "$REV" = "2" ]; then
        ka_log "Revocation list unavailable — status unknown, checking again in 1h"
        SLEEP="$RETRY_UNKNOWN"
    else
        ka_log "Keybox OK — nothing to do"
        cfg_set keybox_valid "Yes"
        back_to_main
    fi
}

ka_lock
sleep 180
while true; do
    cycle
    sleep "$SLEEP"
done
