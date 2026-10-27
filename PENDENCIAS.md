# 📋 LabJura — Quadro de Pendências e Próximos Passos

**Data de Atualização:** 27 de Outubro de 2026

---

## 🚨 1. n8n — Erro 503 ("Database is not ready!")
* **Subdomínio:** `https://n8n-hml.it4b.inf.br`
* **Diagnóstico Confirmado:** Retorno HTTP `503 Service Unavailable` com corpo `{"code":503,"message":"Database is not ready!"}`. O n8n está vivo atrás do Nginx, mas perdeu a conexão com o banco de dados PostgreSQL.
* **Ação para Retomada:**
  - Acessar a VPS via SSH.
  - Verificar o container de banco do n8n (ex: `docker ps | grep postgres` ou `docker logs n8n-db`).
  - Reiniciar os serviços do n8n: `docker restart <container_postgres_n8n> <container_n8n>`.

---

## 💬 2. Chatwoot — Finalização da Automação de Atendimento (SLA 3 Min)
* **Subdomínio:** `https://chat.it4b.inf.br`
* **Status Concluído:**
  - Super Administrador configurado (`Eduardo Trindade` / `IT4B`).
  - Token de Acesso pessoal gerado e validado (guardado em local seguro).
  - Webhook cadastrado com sucesso no Chatwoot (ID: `1`, evento: `message_created`, apontando para `https://n8n-hml.it4b.inf.br/webhook/chatwoot-sla-webhook`).
* **Ação para Retomada (quando o n8n subir):**
  - No fluxo do n8n, colar o token do Chatwoot nos nós **Auto-Resposta Instantânea** e **Alerta Privado**.
  - Mudar a chavinha do fluxo no n8n de `Inactive` para `Active`.

---

## 📦 3. InvenTree — Estoque Laboratorial & Lotes FEFO
* **Subdomínio:** `https://estoque.it4b.inf.br`
* **Status Concluído:**
  - Backend e API REST operacionais (v1.7.0 dev).
  - Token de API gerado via API e validado (válido até Outubro/2027).
  - Acesso direto alternativo para evitar tela branca de login SPA: [https://estoque.it4b.inf.br/accounts/login/](https://estoque.it4b.inf.br/accounts/login/).
* **Ação para Retomada:**
  - No nó **Consultar Estoque InvenTree** do n8n, inserir o token no cabeçalho `Authorization: Token <token_inventree>`.

---

## 🔬 4. GLPI — Patrimônio, Calibrações & Manutenções (ANVISA/PALC)
* **Subdomínio:** `https://patrimonio.it4b.inf.br`
* **Status Concluído:**
  - Container GLPI ativo (HTTP 200 OK) e estável.
* **Ação para Retomada:**
  - Habilitar a API REST em **Configurar ➔ Geral ➔ API**.
  - Gerar o `App-Token` e o `User-Token` (chave remota do usuário `glpi`).
  - Configurar campos customizados de calibração periódica para equipamentos biomédicos.
