#!/usr/bin/env bash
# network-check.sh - checks my lab network and saves a report
# Usage: ./network-check.sh [target-file]

TARGET_FILE="${1:-hosts.txt}"
REPORT="network-report-$(date +%F_%H-%M-%S).txt"

# Stop if the target file is missing or cannot be read.
if [[ ! -r "$TARGET_FILE" ]]; then
    echo "Error: Cannot read $TARGET_FILE"
    echo "Usage: $0 [target-file]"
    exit 1
fi

# Print a section heading.
section() {
    echo
    echo "----- $1 -----"
}

# Ping one target. Return 0 if it replies, 1 if not.
check_host() {
    if ping -c 1 -W 2 "$1" >/dev/null 2>&1; then
        echo "[+] $1 is responding"
        return 0
    else
        echo "[-] No ping response from $1"
        return 1
    fi
}

# Test one TCP port with netcat.
check_port() {
    if nc -z -w 2 "$1" "$2" >/dev/null 2>&1; then
        echo "    [+] port $2 open"
    else
        echo "    [-] port $2 closed"
    fi
}

{
    echo "=================================="
    echo "       NETWORK CHECK REPORT"
    echo "=================================="
    echo "Date:     $(date)"
    echo "Hostname: $(hostname)"
    echo "User:     $(whoami)"

    section "Network Interfaces"
    ip -brief address

    section "Routing Table"
    ip route

    section "Listening Ports"
    ss -tuln

    section "Connectivity Checks"
    TOTAL=0
    UP=0
    while IFS= read -r TARGET || [[ -n "$TARGET" ]]; do
        # Skip empty lines and comments.
        [[ -z "$TARGET" || "$TARGET" == \#* ]] && continue
        TOTAL=$((TOTAL + 1))
        if check_host "$TARGET"; then
            UP=$((UP + 1))
        fi
        for PORT in 22 80; do
            check_port "$TARGET" "$PORT"
        done
    done < "$TARGET_FILE"

    section "Summary"
    echo "Hosts responding: $UP of $TOTAL"

} | tee "$REPORT"

echo
echo "Report saved to: $REPORT"
