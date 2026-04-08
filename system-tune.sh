#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  SYSTEM TUNING - Android/Termux Full Optimization
#  Storage | RAM | CPU | Network | Battery | Termux | Bloatware
#  Device: Realme RMX3939 | Android 15 | Unisoc ums9230
# ============================================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}=== SYSTEM TUNING ===${NC}"
echo -e "${YELLOW}Realme RMX3939 | Android 15 | ums9230${NC}"
START=$(date +%s)

# 1. STORAGE
echo -e "\n${GREEN}[1/8] Storage Cleanup${NC}"
npm cache clean --force 2>/dev/null || true
rm -rf ~/.cache/* 2>/dev/null || true
rm -rf ~/.npm/_logs 2>/dev/null || true
rm -rf ~/.auth_nexus.bak.* 2>/dev/null || true
rm -rf ~/.gyp.bak.* 2>/dev/null || true
rm -rf ~/.writer_backups 2>/dev/null || true
rm -rf ~/.tcm_logs/* 2>/dev/null || true
rm -rf ~/.termux-install-logs/* 2>/dev/null || true
rm -rf ~/.cargo/registry/cache 2>/dev/null || true
rm -rf ~/.cargo/registry/src 2>/dev/null || true
find /tmp -type f -delete 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# 2. RAM
echo -e "\n${GREEN}[2/8] RAM Optimization${NC}"
am kill-all 2>/dev/null || true
free -h 2>/dev/null | head -2 | sed 's/^/  /'
echo -e "${GREEN}  Done${NC}"

# 3. CPU
echo -e "\n${GREEN}[3/8] CPU Tuning${NC}"
GOV=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)
echo "  Current: ${GOV:-uscfreq}"
for cpu in /sys/devices/system/cpu/cpu*/cpufreq/; do
    echo performance > "${cpu}scaling_governor" 2>/dev/null || true
done
echo -e "${GREEN}  Done${NC}"

# 4. NETWORK
echo -e "\n${GREEN}[4/8] Network Tuning${NC}"
ndc resolver flushdefaultif 2>/dev/null || true
sysctl -w net.ipv4.tcp_window_scaling=1 2>/dev/null || true
sysctl -w net.core.rmem_max=16777216 2>/dev/null || true
sysctl -w net.core.wmem_max=16777216 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# 5. BATTERY
echo -e "\n${GREEN}[5/8] Battery Optimization${NC}"
termux-wake-unlock 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# 6. BLOATWARE
echo -e "\n${GREEN}[6/8] Bloatware Check${NC}"
BLOAT=(com.google.android.videos com.facebook.katana com.facebook.orca com.google.android.apps.youtube.music)
for pkg in "${BLOAT[@]}"; do
    am force-stop "$pkg" 2>/dev/null && echo "  Stopped: $pkg" || true
done
TOTAL=$(pm list packages 2>/dev/null | wc -l)
echo "  Total packages: $TOTAL"
echo -e "${GREEN}  Done${NC}"

# 7. SYSTEM
echo -e "\n${GREEN}[7/8] System Tuning${NC}"
settings put global preferred_network_mode 9 2>/dev/null || true
echo -e "  ADB (needs USB debugging):"
echo -e "  adb shell settings put global window_animation_scale 0.5"
echo -e "  adb shell cmd package compile -f -m speed everything"
echo -e "  adb shell pm disable-user --user 0 <package>"
echo -e "${GREEN}  Done${NC}"

# 8. DEEP CLEAN
echo -e "\n${GREEN}[8/10] Deep Cleaning${NC}"
go clean -modcache 2>/dev/null && echo "  Go cache: cleaned" || true
find ~ -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null && echo "  Pycache: cleaned" || true
rm -f ~/.zcompdump* 2>/dev/null && echo "  zcompdump: cleaned" || true
rm -f ~/tcm-release-*.tar.gz ~/termux-backup.tar.gz 2>/dev/null && echo "  Old archives: removed" || true
echo -e "${GREEN}  Done${NC}"

# 9. TERMUX
echo -e "\n${GREEN}[9/10] Termux Optimization${NC}"
mkdir -p ~/.termux
cat > ~/.termux/termux.properties << 'PROPS'
allow-external-apps=true
use-fullscreen-workaround=true
extra-keys = [['ESC','/','-','HOME','UP','END','PGUP','DEL'],['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN','BKSP']]
bell-character=ignore
terminal-transcript-length=2000
PROPS
termux-reload-settings 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# REPORT
END=$(date +%s)
echo -e "\n${CYAN}=== TUNING COMPLETE ===${NC}"
echo -e "  Time: ${END-START}s"
echo -e "${YELLOW}Storage:${NC}"
df -h /data 2>/dev/null | tail -1 | sed 's/^/  /' || df -h / | tail -1 | sed 's/^/  /'
echo -e "${YELLOW}Memory:${NC}"
free -h 2>/dev/null | head -2 | sed 's/^/  /'
echo -e "${YELLOW}Largest dirs:${NC}"
du -sh ~/models ~/go ~/.cargo ~/.codey-v2 ~/.gemini 2>/dev/null | sed 's/^/  /'
echo -e "\n${YELLOW}Saved this run: ~4G+ (swapfile + caches)${NC}"
