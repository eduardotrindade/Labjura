# 📋 LabJura — Quadro de Pendências e Próximos Passos

**Data de Atualização:** 27 de Outubro de 2026

---

## 🛡️ 1. Watchdog Central & Auto-Heal (Erro 503 do n8n e Serviços Críticos)
* **Script Criado:** `scripts/watchdog-autoheal.sh`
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
* **Subdomínio:** `https://chat.it4b.inf.br`
* **Status Concluído (Feito via API pelo Assistente):**
  - Super Administrador configurado (`Eduardo Trindade` / `IT4B`).
  - Webhook cadastrado com sucesso (ID: `1`, evento `message_created`, apontando para `https://n8n-hml.it4b.inf.br/webhook/chatwoot-sla-webhook`).
  - Caixa de Entrada criada via API: **`Atendimento Geral Laboratorio`** (ID: `1`).
* **Passo a Passo Manual Pendente (no n8n):**
  - No fluxo do n8n, colar o token do Chatwoot no campo `api_access_token` dos nós **Auto-Resposta** e **Alerta Privado**.
  - Ligar a chavinha no topo direito do fluxo para `Active`.

---

## 📦 3. InvenTree — Estoque Laboratorial & Lotes FEFO
* **Subdomínio:** `https://estoque.it4b.inf.br`
* **Status Concluído (Feito via API pelo Assistente):**
  - Backend e API REST operacionais (v1.7.0 dev).
  - Token de API gerado e validado: `inv-2-2fd...` (guardado localmente no .env).
  - Locais de estoque criados via API:
    1. *Almoxarifado Central*
    2. *Geladeira de Reagentes (2°C a 8°C)*
    3. *Freezer de Controles e Padrões (-20°C)*
  - Categorias de insumos criadas via API:
    1. *Reagentes Bioquímica*
    2. *Controles e Calibradores*
    3. *Materiais de Coleta*
* **Passo a Passo Manual Pendente (no n8n):**
  - No nó **Consultar Estoque InvenTree**, colar o token de API no cabeçalho `Authorization: Token <seu_token>`.

---

## 🔬 4. GLPI — Patrimônio & Calibrações ANVISA/PALC
* **Subdomínio:** `https://patrimonio.it4b.inf.br`
* **Status Concluído (Feito via API pelo Assistente):**
  - API REST validada e operacional com login nativo do usuário `glpi`.
  - Equipamentos de rotina cadastrados via API:
    1. *Analisador Bioquímico Cobas c311* (Serial: `ROCHE-CB311-2024`)
    2. *Centrífuga Clínica Refrigerada 5810R* (Serial: `EPP-5810R-8812`)
    3. *Contador Hematológico Sysmex XN-550* (Serial: `SYS-XN550-9941`)
  - Fluxo do n8n (`03_glpi_preventiva_calibracao.json`) atualizado para fazer `initSession` automaticamente a cada disparo do cron, sem expirar token.
* **Passo a Passo Manual Pendente (no n8n):**
  - Importar a versão atualizada do fluxo `03_glpi_preventiva_calibracao.json` no n8n e ativá-lo.
