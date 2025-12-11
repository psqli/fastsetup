#!/bin/sh

# This script lowers the swappiness value for the system to prioritize the eviction of file-backed pages.
# The common default value is 60, which balances between the evicting of anonymous and file-backed pages.

CONFIG_FILE="/etc/sysctl.d/90-vm-swappiness.conf"
TARGET_SWAPPINESS="10"

# Check for root
if [ "$(id -u)" -ne 0 ]; then
	echo "Error: This script must be run as root" >&2
	exit 1
fi

CURRENT_SWAPPINESS=$(sysctl -n vm.swappiness)

echo "Swappiness:  current=$CURRENT_SWAPPINESS  desired=$TARGET_SWAPPINESS" >&2

SWAPPINESS_ASSIGNMENT="vm.swappiness=$TARGET_SWAPPINESS"

# Write to the configuration file for persistence
cat <<EOF >"$CONFIG_FILE"
# $(date -Iseconds) Swappiness was changed from $CURRENT_SWAPPINESS to $TARGET_SWAPPINESS
$SWAPPINESS_ASSIGNMENT
EOF

# Apply changes immediately
sysctl -w "$SWAPPINESS_ASSIGNMENT" >&2
