# 📋 LabJura — Quadro de Status e Conclusões

**Data de Atualização:** 27 de Outubro de 2026

---

## 🛡️ 1. Watchdog Central & Auto-Heal (Erro 503 do n8n e Serviços Críticos)
* **Status:** ✅ Concluído e Versionado.
* **Script:** `scripts/watchdog-autoheal.sh`
* **Healthchecks no Compose:** Adicionados em `docker-compose.yml` para MariaDB, PostgreSQL, Redis, InvenTree e Chatwoot.
* **O que o Watchdog faz:**
  - Consulta `https://n8n-hml.it4b.inf.br`. Se retornar `503` ou `Database is not ready!`, reinicia automaticamente os containers do n8n e do seu banco.
  - Monitora `Chatwoot`, `InvenTree` e `GLPI`. Se detectar instabilidade (`500`, `502`, `503`), reinicia os respectivos containers.
  - Verifica a conectividade do PostgreSQL (`pg_isready`) e Redis (`ping`).
* **Instalação na VPS (Crontab a cada 1 minuto):**
  ```bash
  chmod +x /opt/labjura/scripts/watchdog-autoheal.sh
  (crontab -l 2>/dev/null; echo "* * * * * /opt/labjura/scripts/watchdog-autoheal.sh") | crontab -
  ```

---

## 💬 2. Chatwoot — Atendimento ao Paciente & SLA 3 Min
* **Status:** ✅ Concluído, Integrado e Validado.
* **Subdomínio:** `https://chat.it4b.inf.br`
* **Realizações:**
  - Super Administrador configurado (`Eduardo Trindade` / `IT4B`).
  - Webhook cadastrado com sucesso (ID: `1`, evento `message_created`, apontando para `https://n8n-hml.it4b.inf.br/webhook/chatwoot-sla-webhook`).
  - Caixa de Entrada criada via API: **`Atendimento Geral Laboratorio`** (ID: `1`).
  - Canal de notificação interna testado com sucesso (Conversa 1).

---

## 📦 3. InvenTree — Estoque Laboratorial & Lotes FEFO
* **Status:** ✅ Concluído, Integrado e Validado.
* **Subdomínio:** `https://estoque.it4b.inf.br`
* **Realizações:**
  - Backend e API REST operacionais (v1.7.0 dev).
  - Token de API gerado e validado via API.
  - Locais de estoque criados via API:
    1. *Almoxarifado Central*
    2. *Geladeira de Reagentes (2°C a 8°C)*
    3. *Freezer de Controles e Padrões (-20°C)*
  - Categorias de insumos criadas via API:
    1. *Reagentes Bioquímica*
    2. *Controles e Calibradores*
    3. *Materiais de Coleta*
  - Nó do n8n testado e retornando dados com sucesso.

---

## 🔬 4. GLPI — Patrimônio & Calibrações ANVISA/PALC
* **Status:** ✅ Concluído, Integrado e Validado.
* **Subdomínio:** `https://patrimonio.it4b.inf.br`
* **Realizações:**
  - API REST validada e operacional com login nativo do usuário `glpi`.
  - Equipamentos de rotina cadastrados via API:
    1. *Analisador Bioquímico Cobas c311* (Serial: `ROCHE-CB311-2024`)
    2. *Centrífuga Clínica Refrigerada 5810R* (Serial: `EPP-5810R-8812`)
    3. *Contador Hematológico Sysmex XN-550* (Serial: `SYS-XN550-9941`)
  - Fluxo do n8n (`03_glpi_preventiva_calibracao.json`) atualizado com `initSession` automático e entrega de alertas no Chatwoot testada com sucesso!
