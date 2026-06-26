#!/usr/bin/env bash
set -u

ENV_FILE="/etc/securebank/telegram.env"
LOG_FILE="/var/log/securebank-autofix.log"

EVENT_STATUS="${1:-UNKNOWN}"
ALERT_SUBJECT="${2:-}"
ALERT_MESSAGE="${3:-}"
HOST_NAME="${4:-}"
SEVERITY="${5:-}"

source "$ENV_FILE"

log() {
  echo "[$(date '+%F %T')] $*" >> "$LOG_FILE"
}

send_telegram() {
  local text="$1"
  curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "parse_mode=HTML" \
    --data-urlencode "text=${text}" >> "$LOG_FILE" 2>&1
}

payload="${ALERT_SUBJECT} ${ALERT_MESSAGE}"
service=""
autofix="no"

case "$payload" in
  *Filebeat*|*filebeat*) service="filebeat"; autofix="yes" ;;
  *Kibana*|*kibana*) service="kibana"; autofix="yes" ;;
  *Zabbix\ Agent2*|*zabbix-agent2*) service="zabbix-agent2"; autofix="yes" ;;
  *Apache2*|*apache2*) service="apache2"; autofix="yes" ;;
  *Nginx*|*nginx*) service="nginx"; autofix="yes" ;;
  *Elasticsearch*|*elasticsearch*) service="elasticsearch"; autofix="no" ;;
  *Wazuh*|*wazuh*) service="wazuh-manager"; autofix="no" ;;
  *Zabbix\ Server*|*zabbix-server*) service="zabbix-server"; autofix="no" ;;
esac

log "START event_status=$EVENT_STATUS host=$HOST_NAME severity=$SEVERITY subject=$ALERT_SUBJECT service=$service autofix=$autofix"

if [[ "$EVENT_STATUS" != "PROBLEM" ]]; then
  send_telegram "SecureBank recovery/update: ${ALERT_SUBJECT} on ${HOST_NAME}"
  log "END non-problem event"
  exit 0
fi

if [[ -z "$service" ]]; then
  send_telegram "SecureBank alert received, but no service mapping was found: ${ALERT_SUBJECT}"
  log "END no service mapping"
  exit 0
fi

before="$(sudo -n /usr/bin/systemctl is-active "$service" 2>&1)"
before_rc=$?
log "CHECK service=$service before='$before' rc=$before_rc"

if [[ "$autofix" != "yes" ]]; then
  send_telegram "SecureBank check-only alert: ${service} is ${before}. No automatic restart is allowed."
  log "END check-only"
  exit 0
fi

if [[ "$before" == "active" ]]; then
  send_telegram "SecureBank alert investigated: ${service} is already active."
  log "END already active"
  exit 0
fi

restart_output="$(sudo -n /usr/bin/systemctl restart "$service" 2>&1)"
restart_rc=$?
log "RESTART service=$service rc=$restart_rc output='$restart_output'"

sleep 5

after="$(sudo -n /usr/bin/systemctl is-active "$service" 2>&1)"
after_rc=$?
log "VERIFY service=$service after='$after' rc=$after_rc"

if [[ "$after" == "active" ]]; then
  send_telegram "SecureBank autofix succeeded: ${service} was ${before}, now ${after}."
  log "END success"
else
  send_telegram "SecureBank autofix failed: ${service} was ${before}, now ${after}. Manual investigation required."
  log "END failed"
fi
