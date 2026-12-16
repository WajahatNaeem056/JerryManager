# Pixel Canary devices offered by the PIF device picker: "Model|product"
# Built-in copy, used only when the live list cannot be downloaded.
PIF_DEVICE_LIST="Pixel 7|panther_beta
Pixel 7 Pro|cheetah_beta
Pixel 7a|lynx_beta
Pixel Fold|felix_beta
Pixel Tablet|tangorpro_beta
Pixel 8|shiba_beta
Pixel 8 Pro|husky_beta
Pixel 8a|akita_beta
Pixel 9|tokay_beta
Pixel 9 Pro|caiman_beta
Pixel 9 Pro XL|komodo_beta
Pixel 9 Pro Fold|comet_beta
Pixel 9a|tegu_beta
Pixel 10|frankel_beta
Pixel 10 Pro|blazer_beta
Pixel 10 Pro XL|mustang_beta
Pixel 10 Pro Fold|rango_beta
Pixel 10a|stallion_beta
Pixel 11|cubs_beta
Pixel 11 Pro|grizzly_beta
Pixel 11 Pro XL|kodiak_beta
Pixel 11 Pro Fold|yogi_beta"

# model name for a product (empty if unknown)
pif_model_of() {
  printf '%s\n' "$PIF_DEVICE_LIST" | awk -F'|' -v p="$1" '$2==p{print $1; exit}'
}

# Same live list as Play Integrity Fix [INJECT]; keeps the built-in one on any failure. Needs lib/common.sh.
pif_refresh_devices() {
  _pd_tmp="/data/adb/JerryManager/.pif_devices_$$.tmp"
  mkdir -p "${_pd_tmp%/*}" 2>/dev/null
  for _pd_url in \
    "https://fastly.jsdelivr.net/gh/KOWX712/PlayIntegrityFix@bot/device_list.json" \
    "https://raw.githubusercontent.com/KOWX712/PlayIntegrityFix/bot/device_list.json" \
    "https://gh.sevencdn.com/https://raw.githubusercontent.com/KOWX712/PlayIntegrityFix/bot/device_list.json"
  do
    download "$_pd_url" "$_pd_tmp" >/dev/null 2>&1 || continue
    _pd_list=$(tr '{},' '\n\n\n' < "$_pd_tmp" | awk -F'"' '
      $2=="model"{m=$4} $2=="product"{p=$4}
      m!="" && p ~ /^[a-z0-9]+_beta$/ {print m "|" p; m=""; p=""}')
    [ -n "$_pd_list" ] && { PIF_DEVICE_LIST="$_pd_list"; break; }
  done
  rm -f "$_pd_tmp"
}
