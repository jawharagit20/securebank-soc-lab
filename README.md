# SecureBank SOC and Monitoring Lab

This repository contains my SecureBank SOC and monitoring lab implementation.

## Project Team

- El Ghazi Yassine
- Jawhara Khachchab
- Asma Daoui

The project includes:

- SIEM architecture with Wazuh, Elasticsearch, and Kibana
- Log collection from the monitored WEB server
- Security monitoring scenarios and alerting
- Zabbix service monitoring
- Telegram alert notification
- Zabbix autofix for selected services
- OpenClaw operator control for SIEM and WEB administration

## Lab Topology

- **VM-SIEM**: Elasticsearch, Kibana, Wazuh Manager, Filebeat, Zabbix Server, Zabbix Agent2, Apache2, Nginx
- **VM-WEB**: Apache/DVWA, Wazuh Agent, Zabbix Agent2, SSH
- **CachyOS host**: OpenClaw gateway and operator scripts
- **Windows/VMware host**: VMware NAT and port forwarding through ZeroTier

Forwarded ports:

| Service | Port |
|---|---:|
| SIEM SSH | 22129 |
| WEB SSH | 22130 |
| Kibana | 25601 |
| Zabbix | 28080 |

## Report

The final project report is available here:

```text
report/SecureBank_Project_Report.pdf
```

## Scripts

The `scripts/` directory contains the main helper scripts used during the lab:

- `sb-status`: check SIEM, WEB, and forwarded port health
- `sb-run`: execute commands on SIEM or WEB through SSH
- `sb-investigate`: collect status, Zabbix checks, recent alerts, and autofix logs
- `securebank-autofix.sh`: Zabbix action script used for automatic recovery

`sb-elastic-alerts` requires Elasticsearch credentials through the `ELASTIC_AUTH`
environment variable:

```bash
ELASTIC_AUTH='username:password' scripts/sb-elastic-alerts 120
```

## Config Examples

The `configs/` directory contains sanitized examples for Zabbix user parameters, sudoers rules, and OpenClaw SSH configuration.

No real tokens, passwords, private SSH keys, or secret values are included.
