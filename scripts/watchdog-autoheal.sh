#!/usr/bin/env bash
# ==============================================================================
# LABJURA & ECOSSISTEMA - WATCHDOG CENTRAL & AUTO-HEAL
# ==============================================================================
# Monitora serviços críticos e reinicia containers automaticamente em falhas.
#
# Serviços Monitorados:
# 1. n8n (Orquestrador) - Detecta 503 ("Database is not ready!") e reinicia o banco e container
# 2. Chatwoot (Atendimento / SLA 3 Min)
# 3. InvenTree (Estoque / FEFO)
# 4. GLPI (Patrimônio / Calibração)
# 5. Bancos e Cache (PostgreSQL, MariaDB, Redis)
# ==============================================================================

set -uo pipefail

LOG_FILE="/var/log/labjura-watchdog.log"
DATE_NOW() { date "+%Y-%m-%d %H:%M:%S"; }

log() {
    echo "[$(DATE_NOW)] $1" | tee -a "$LOG_FILE"
}

# ------------------------------------------------------------------------------
# 1. MONITORAMENTO & AUTO-HEAL: n8n
# ------------------------------------------------------------------------------
check_n8n() {
    local url="https://n8n-hml.it4b.inf.br"
    local http_code
    local body

    http_code=$(curl -k -s -o /dev/null -w "%{http_code}" "$url" || echo "000")
    
    if [ "$http_code" = "503" ]; then
        body=$(curl -k -s "$url" || echo "")
        log "[ALERTA] n8n retornou HTTP 503! Corpo da resposta: $body"
        
        # Procurar containers relacionados ao n8n
        local n8n_containers
        n8n_containers=$(docker ps -a --format '{{.Names}}' | grep -iE 'n8n.*(db|postgres)|postgres.*n8n|n8n' || true)
        
        if [ -n "$n8n_containers" ]; then
            log "[AUTO-HEAL] Reiniciando containers do n8n: $n8n_containers"
            for c in $n8n_containers; do
                docker restart "$c" >> "$LOG_FILE" 2>&1 || true
            done
            log "[AUTO-HEAL] Containers do n8n reiniciados com sucesso."
        else
            log "[AVISO] Nenhum container com nome 'n8n' encontrado diretamente. Verificando docker compose..."
            # Tentar reiniciar na pasta padrao se existir
            for dir in /opt/n8n /home/*/n8n /opt/mensageria/n8n; do
                if [ -d "$dir" ] && [ -f "$dir/docker-compose.yml" ]; then
                    log "[AUTO-HEAL] Reiniciando stack n8n em $dir..."
                    (cd "$dir" && docker compose restart) >> "$LOG_FILE" 2>&1 || true
                    break
                fi
            done
        fi
    elif [ "$http_code" = "000" ] || [ "$http_code" = "502" ]; then
        log "[ALERTA] n8n inoperante (HTTP $http_code). Tentando recuperar container n8n..."
        docker ps --format '{{.Names}}' | grep -i 'n8n' | xargs -r docker restart >> "$LOG_FILE" 2>&1 || true
    else
        # Operacional
        :
    fi
}

# ------------------------------------------------------------------------------
# 2. MONITORAMENTO & AUTO-HEAL: CHATWOOT
# ------------------------------------------------------------------------------
check_chatwoot() {
    local url="https://chat.it4b.inf.br"
    local http_code
    http_code=$(curl -k -s -o /dev/null -w "%{http_code}" "$url" || echo "000")

    # Chatwoot responde 200 ou 302 em operacao normal
    if [ "$http_code" != "200" ] && [ "$http_code" != "302" ]; then
        log "[ALERTA] Chatwoot instavel (HTTP $http_code). Reiniciando labjura_chatwoot_web e worker..."
        docker restart labjura_chatwoot_web labjura_chatwoot_worker >> "$LOG_FILE" 2>&1 || true
    fi
}

# ------------------------------------------------------------------------------
# 3. MONITORAMENTO & AUTO-HEAL: INVENTREE
# ------------------------------------------------------------------------------
check_inventree() {
    local url="https://estoque.it4b.inf.br/api/"
    local http_code
    http_code=$(curl -k -s -o /dev/null -w "%{http_code}" "$url" || echo "000")

    if [ "$http_code" != "200" ]; then
        log "[ALERTA] InvenTree instavel (HTTP $http_code). Reiniciando labjura_inventree_server e worker..."
        docker restart labjura_inventree_server labjura_inventree_worker >> "$LOG_FILE" 2>&1 || true
    fi
}

# ------------------------------------------------------------------------------
# 4. MONITORAMENTO & AUTO-HEAL: GLPI
# ------------------------------------------------------------------------------
check_glpi() {
    local url="https://patrimonio.it4b.inf.br"
    local http_code
    http_code=$(curl -k -s -o /dev/null -w "%{http_code}" "$url" || echo "000")

    if [ "$http_code" != "200" ]; then
        log "[ALERTA] GLPI instavel (HTTP $http_code). Reiniciando labjura_glpi e labjura_glpi_db..."
        docker restart labjura_glpi_db labjura_glpi >> "$LOG_FILE" 2>&1 || true
    fi
}

# ------------------------------------------------------------------------------
# 5. MONITORAMENTO: BANCO POSTGRESQL & REDIS DO LABJURA
# ------------------------------------------------------------------------------
check_databases() {
    if docker ps --format '{{.Names}}' | grep -q 'labjura_postgres'; then
        if ! docker exec labjura_postgres pg_isready -U postgres >/dev/null 2>&1; then
            log "[ALERTA] PostgreSQL do LabJura nao esta aceitando conexoes! Reiniciando..."
            docker restart labjura_postgres >> "$LOG_FILE" 2>&1 || true
        fi
    fi

    if docker ps --format '{{.Names}}' | grep -q 'labjura_redis'; then
        if ! docker exec labjura_redis redis-cli ping >/dev/null 2>&1; then
            log "[ALERTA] Redis do LabJura travado! Reiniciando..."
            docker restart labjura_redis >> "$LOG_FILE" 2>&1 || true
        fi
    fi
}

# ------------------------------------------------------------------------------
# EXECUCAO DE TODAS AS CHECAGENS
# ------------------------------------------------------------------------------
main() {
    check_n8n
    check_chatwoot
    check_inventree
    check_glpi
    check_databases
}

main "$@"
