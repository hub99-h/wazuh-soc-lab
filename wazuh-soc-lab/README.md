# Open-Source SOC/SIEM Lab with Wazuh and pfSense

A complete SOC lab for a small enterprise, built during my summer internship (2026): a network segmented by pfSense, monitored by the Wazuh SIEM with custom detection rules, MITRE ATT&CK mapping, Grafana dashboards and an automated response that blocks attackers.

**Stack:** Wazuh 4.14 (manager, indexer, dashboard) · pfSense CE 2.6 · Grafana · Kali Linux (Hydra, Nikto, Nmap) · DVWA · VMware Workstation

## Architecture

![Architecture](screenshots/02-architecture.png)

The network has three zones, isolated with VMware LAN segments and routed by pfSense:

| Zone | Subnet | Hosts |
|---|---|---|
| Inside | 10.10.1.0/24 | User workstation (Wazuh agent), analyst/attacker machine (Kali) |
| DMZ | 192.168.40.0/24 | Web server: Apache + DVWA + SSH (Wazuh agent) |
| SOC | 192.168.30.0/24 | Wazuh manager, indexer, dashboard and Grafana |

![Network topology](screenshots/03-network-topology.png)

pfSense rules allow the DMZ agents to reach Wazuh (ports 1514–1515), block the DMZ from reaching the Inside zone, and let the SOC zone reach everything.

## What I built

1. **Wazuh all-in-one deployment** on Ubuntu 22.04, with agents on the DMZ web server and the internal workstation, organized in zone groups.
2. **pfSense log integration:** pfSense sends its firewall logs to Wazuh over syslog (UDP 514). The default rules did not recognize the format, so I wrote a custom decoder and two rules, validated with `wazuh-logtest`:
   - **100100:** one alert per blocked packet.
   - **100101:** 10 blocks from the same source within 60 seconds raise a possible-scan alert, mapped to MITRE **T1046 (Network Service Discovery)**.
3. **Grafana dashboards** connected to the Wazuh indexer: alerts over time, by severity, by agent, top rules, MITRE techniques and pfSense blocks.
4. **Automated response:** when rule 5712 (repeated SSH authentication failures) fires, `firewall-drop` blocks the attacker's IP on the targeted host for 180 seconds.

## Attack scenarios and detection

| Attack (from Kali) | Tool | Detection in Wazuh | MITRE ATT&CK |
|---|---|---|---|
| SQL injection and XSS on the web server | Browser / DVWA | Alerts from Apache logs | Exploit Public-Facing Application |
| SSH brute force | Hydra | 82 authentication-failure alerts, then attacker blocked automatically | Brute Force, Password Guessing |
| Web vulnerability scan | Nikto | 7,129 events | Vulnerability Scanning |
| Port scan | Nmap | 472 alerts, including the custom pfSense correlation rule | Network Service Discovery (T1046) |

| SSH brute force detected | Nmap scan detected |
|---|---|
| ![](screenshots/22-ssh-brute-force-detection.png) | ![](screenshots/24-nmap-scan-detection.png) |

![Grafana SOC dashboard](screenshots/19-grafana-mitre-and-top-rules.png)

## Repository content

```
rules/local_rules.xml         custom rules 100100 and 100101
decoders/local_decoder.xml    custom pfSense decoder
config/remote-syslog.xml      syslog listener for pfSense logs
config/active-response.xml    automatic blocking of SSH brute force
config/agent-install.sh       agent installation and enrollment
screenshots/                  every step of the lab
```

## Next steps

Add a SOAR platform for richer response playbooks, threat-intelligence feeds to enrich alerts, Windows agents, and extend the monitoring to cloud environments.
