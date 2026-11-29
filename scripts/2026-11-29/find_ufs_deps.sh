#!/bin/bash
set -uo pipefail
K=/root/sm8450-kernel
C=/root/sm8450-out/.config

find_cfg() {
	local sym="$1" label="$2"
	echo "=== $label ($sym) ==="
	local f
	f=$(grep -rl "EXPORT_SYMBOL.*$sym\b" "$K/drivers" "$K/scsi" "$K/crypto" 2>/dev/null | head -1)
	if [ -n "$f" ]; then
		echo "  defined in: $f"
		# find the Kconfig option that guards this file
		local dir=$(dirname "$f")
		while [ "$dir" != "$K" ] && [ "$dir" != "/" ]; do
			if [ -f "$dir/Makefile" ] && grep -q "$(basename "$f")" "$dir/Makefile" 2>/dev/null; then
				grep "$(basename "$f")" "$dir/Makefile" | head -2 | sed 's/^/    /'
			fi
			dir=$(dirname "$dir")
		done
	else
		echo "  (not found)"
	fi
}

find_cfg crypto_qti_disable "crypto_qti_disable"
find_cfg ipc_log_string "ipc_log_string"
find_cfg ufshcd_qti_hba_init_crypto_capabilities "ufshcd_qti_hba_init_crypto_capabilities"
find_cfg ufs_qcom_phy_set_tx_lane_enable "ufs_qcom_phy_set_tx_lane_enable"
find_cfg qcom_clk_set_flags "qcom_clk_set_flags"

echo
echo "=== 当前配置值 ==="
grep -E 'CONFIG_IPC_LOGGING|CONFIG_PHY_QCOM_UFS|CONFIG_COMMON_CLK_QCOM|CONFIG_CRYPTO|CONFIG_SCSI_UFS' "$C" | head -20
