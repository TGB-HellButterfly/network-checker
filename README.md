
# network-checker

A lightweight Bash script that checks your lab network, tests host and port reachability, and saves a timestamped report.

## What It Does

`network-checker` gathers basic network diagnostics from your machine (interfaces, routing table, and listening ports), then pings a list of target hosts and checks whether TCP ports 22 (SSH) and 80 (HTTP) are open. All output is displayed in the terminal and saved to a dated report file for later comparison.

## Features

- Readable target list (`hosts.txt`) with support for comments and blank lines
- Clean error handling when the target file is missing or unreadable
- ICMP reachability check with `ping`
- TCP port checks (22 and 80) with `nc`
- System information, network interfaces, routing table, and listening ports
- Timestamped report file generated on every run
- Optional daily automation with cron

## Requirements

The following tools must be installed:

- `ip` (from `iproute2`)
- `ss` (from `iproute2`)
- `ping` (from `iputils-ping`)
- `nc` (Netcat – `netcat-traditional` recommended)

On Kali / Debian / Ubuntu:

```bash
sudo apt update
sudo apt install -y iproute2 iputils-ping netcat-traditional


## How to Run

```bash
# Clone the repository
git clone https://github.com/<your-username>/network-checker.git
cd network-checker

# Make the script executable
chmod +x network-check.sh

# Run with the default hosts.txt
./network-check.sh

# Or supply a custom target file
./network-check.sh my-targets.txt
```

## hosts.txt Format

```
127.0.0.1
# a documentation address - nothing answers here
192.0.2.1
```

- One IP address (or hostname) per line
- Lines starting with `#` are treated as comments and skipped
- Empty lines are ignored

## Example Output

```
==================================
       NETWORK CHECK REPORT
==================================
Date:     Sat Dec 12 08:30:01 AM UTC 2026
Hostname: kali
User:     kali

----- Network Interfaces -----
lo               UNKNOWN        127.0.0.1/8
eth0             UP             192.168.1.50/24

----- Routing Table -----
default via 192.168.1.1 dev eth0
192.168.1.0/24 dev eth0 proto kernel scope link src 192.168.1.50

----- Listening Ports -----
Netid  State   Recv-Q  Send-Q  Local Address:Port  Peer Address:Port
udp    UNCONN  0       0       0.0.0.0:68          0.0.0.0:*
tcp    LISTEN  0       128     0.0.0.0:22          0.0.0.0:*
tcp    LISTEN  0       128     0.0.0.0:80          0.0.0.0:*

----- Connectivity Checks -----
[+] 127.0.0.1 is responding
    [+] port 22 open
    [+] port 80 open
[-] No ping response from 192.0.2.1
    [-] port 22 closed
    [-] port 80 closed

----- Summary -----
Hosts responding: 1 of 2

Report saved to: network-report-2026-12-12_08-30-01.txt
```

## Tests

| Test | Command | Expected Result | Screenshot |
|------|---------|-----------------|------------|
| a – Normal run | `./network-check.sh` | `127.0.0.1` responds, ports 22 and 80 open | ![test-a-normal](network-checker/screenshots/20261212_184906.png) |
| b – Host down | Same run (scroll to end) | No response from `192.168.0.2`, both ports closed, summary shows 1 of 2 | ![test-b-host-down](network-checker/screenshots/Screenshot From 2026-12-12 19-15-23.png) |
| c – Missing file | `./network-check.sh nothing.txt` | Error message and exit code 1 | ![test-c-missing-file](network-checker/screenshots/20261212_190421.png) |

## Schedule (Cron)

To run the check automatically every day at 08:30:

```bash
crontab -e
```

Add this line:

```
30 8 * * * cd $HOME/network-checker && ./network-check.sh > /dev/null 2>&1
```

Verify with:

```bash
crontab -l
```

![cron](screenshots/cron.png)

## AI Use

AI assisted with structuring the README and clarifying explanations. All code, testing, and screenshots were created and verified on my own Kali Linux lab.

## License

MIT
```
