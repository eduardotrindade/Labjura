# LabJura

**Gestão de operações em laboratório clínico**

Três rotinas concentram o trabalho da equipe: priorizar atendimentos, usar reagentes antes do vencimento e programar calibrações. O LabJura conecta os sistemas responsáveis por essas rotinas por meio de fluxos no n8n.

## Arquitetura funcional

```mermaid
flowchart TD
  A[Chatwoot] --> D[n8n]
  B[InvenTree] --> D
  C[GLPI] --> D
  D --> E[Triagem e acompanhamento do SLA]
  D --> F[Alertas de estoque e validade]
  D --> G[Calibração preventiva]
```

## Como validar os fluxos

| Rotina | Cenário de teste com dados fictícios | Resultado esperado |
| --- | --- | --- |
| Atendimento | Abrir um chamado sem resposta | Acompanhar a meta de três minutos para triagem. |
| Estoque | Cadastrar dois lotes com validades distintas | Priorizar o lote que vence primeiro, conforme a regra FEFO. |
| Patrimônio | Simular um equipamento próximo da data de calibração | Sinalizar a necessidade de manutenção preventiva. |

## 🚀 Como Executar Localmente

### 1. Pré-requisitos
- Docker & Docker Compose instalados.
- Git.

### 2. Configurar o Ambiente
Copie o arquivo de exemplo caso deseje customizar portas ou senhas:
```bash
cp .env.example .env
```

### 3. Subir os Containers
```bash
docker compose up -d
```

### 4. Acesso e segurança

Consulte o arquivo de composição para identificar as portas locais. Configure credenciais exclusivas para cada serviço e ambiente em um gerenciador de segredos. Use dados fictícios para validar os [fluxos do n8n](./workflows-n8n). Não inclua dados de pacientes, senhas ou endereços internos em exemplos, capturas ou logs públicos.

## 📂 Estrutura do Repositório

```
LabJura/
├── .env.example                    # Template de variáveis para VPS e Local
├── .gitignore                      # Protege senhas, volumes e dados de produção
├── docker-compose.yml              # Orquestrador local/produção da stack
├── DEPLOY_VPS.md                   # Guia passo a passo de subida para GitHub e VPS
├── scripts/
│   └── init-multi-postgres.sh      # Inicialização automática de múltiplos bancos
├── glpi/                           # Mapeamento de arquivos, plugins e configs GLPI
├── inventree/                      # Dados e mídias de estoque do InvenTree
├── chatwoot/                       # Storage de conversas e anexos do Chatwoot
└── workflows-n8n/                  # Fluxos prontos para importar no n8n da VPS
    ├── 01_sla_3min_chatwoot_triagem.json
    ├── 02_inventree_alerta_fefo_estoque.json
    └── 03_glpi_preventiva_calibracao.json
```

---

## 🔄 Fluxos de Integração no n8n

Os arquivos na pasta `workflows-n8n/` estão prontos para importação no n8n que já roda na sua VPS:

1. **`01_sla_3min_chatwoot_triagem.json`**:
   - Escuta o webhook do Chatwoot no primeiro contato do paciente.
   - Envia resposta imediata em menos de 10 segundos com menu de autoatendimento (laudos/preparo).
   - Ativa um temporizador watchdog (2.5 minutos): se nenhum atendente humano assumir a conversa, dispara alerta urgente na equipe.
2. **`02_inventree_alerta_fefo_estoque.json`**:
   - Executa diariamente às 07:00 da manhã.
   - Analisa reagentes vencidos e reagentes com vencimento em menos de 15 dias (regra FEFO).
   - Abre chamado automático com prioridade alta no GLPI para compras/reposição.
3. **`03_glpi_preventiva_calibracao.json`**:
   - Executa semanalmente às segundas-feiras às 08:00.
   - Mapeia equipamentos biomédicos pendentes de calibração periódica (ANVISA/PALC) e notifica os responsáveis.
