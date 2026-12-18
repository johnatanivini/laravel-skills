# Laravel Architecture Skills (`iv-*`)

Esteira completa de skills para projetos **Laravel** com **Ports & Adapters / Arquitetura Hexagonal (`src/` separado de `app/`)**, **SDD (Spec-Driven Development)**, **Frontend desacoplado (Vue, React, Blade, Livewire)**, **SEO**, **Bloqueio Anti-Robôs/IAs**, **Testes Full-Stack + Playwright QA** e **Deploy Zero-Downtime**.

Compatível com **Agy (Antigravity)**, **Claude Code**, **Gemini CLI**, **Codex CLI** e ferramentas compatíveis com `.agents/skills`.

---

## Instalação

### No projeto atual (workspace)

```bash
# Padrão: instala em .agents/skills (Agy, Codex, OpenCode, etc.)
./install.sh

# Para todas as IAs (.agents/skills, .claude/skills e .gemini/skills)
./install.sh --all

# Alvos específicos
./install.sh --agy
./install.sh --claude
./install.sh --gemini
```

### Globalmente na máquina (vale para qualquer projeto)

```bash
# Global no Agy (~/.gemini/antigravity-cli/skills e ~/.agents/skills)
./install.sh --agy --global

# Global em todas as IAs
./install.sh --all --global
```

### Via `curl` em um projeto novo (após publicar no GitHub)

```bash
curl -fsSL https://raw.githubusercontent.com/<usuario>/<repo>/main/install.sh | bash -s -- --all
```

> Consulte todas as opções com `./install.sh --help`.

---

## Fluxo de Uso (Passo a Passo)

Use `iv-planejar` antes (quando quiser especificar), **`iv-dev`** no dia a dia de implementação e **`iv-release`** ao fechar uma versão para produção:

```text
iv-planejar (opcional) ──▶ [ iv-dev = iv-construir ──▶ iv-testar ──▶ iv-revisar ] ──▶ [ iv-release = iv-testar ──▶ iv-testar-qa ──▶ iv-revisar ──▶ iv-deploy ──▶ iv-changelog ]
```

- **Atalho de desenvolvimento (`iv-dev`):**
  > *"Use `iv-dev` para implementar a SPEC-001."*
  > *"Use `iv-dev` para criar o módulo de checkout com Pix."*
- **Atalho de release (`iv-release`):**
  > *"Use `iv-release` para fechar a nova versão e preparar o deploy."*

### 1. Planejar (`iv-planejar`)
Use **antes de escrever código** para qualquer feature ou refatoração.
- **O que faz:** lê `composer.json` e `package.json`, identifica a stack, cria a especificação em `docs/specs/NNN-nome.md`, documenta telas/fluxos/regras em `docs/frontend/NNN-nome.md` (quando houver UI) e registra decisões estruturais em `docs/adr/`.
- **Como pedir para a IA:**
  > *"Use `iv-planejar` para especificar o módulo de checkout com pagamento via Pix e tela em Vue.js."*
- **Saída:** arquivos de especificação para você revisar e aprovar antes da implementação.

### 2. Construir (`iv-construir`)
Use **após aprovar a Spec** gerada no passo anterior.
- **O que faz:** implementa de dentro para fora:
  1. `src/{Modulo}/Core` (Hexágono puro sem Laravel/Eloquent: UseCases/Actions, Entities/VOs, Enums e `Ports/`)
  2. `src/{Modulo}/Adapters` (`Persistence/` com repositórios e Models anêmicos, `Gateways/` com ACL/resiliência HTTP, `Messaging/`) + `app/` apenas para o Laravel (`Controllers`, `FormRequests`, `Policies`, `Providers` com bind `Port -> Adapter`)
  3. Frontend desacoplado (`Pages/`, `Components/`, `Composables/` ou `Hooks/`, `Services/`, `Types/` ou Blade/Livewire), SEO e bloqueio anti-robôs/IAs (`robots.txt`, `X-Robots-Tag`, `RateLimiter`, Honeypot, Turnstile).
- **Regras aplicadas:** `declare(strict_types=1);` em todo PHP, zero `if/elseif` encadeados, zero `env()` fora de `config/`, zero queries N+1.
- **Como pedir para a IA:**
  > *"Aprovado. Use `iv-construir` para implementar a SPEC-001."*

### 3. Testar (`iv-testar` e `iv-testar-qa`)
Use para criar e rodar a pirâmide completa de testes.
- **`iv-testar`:**
  - **Backend (Pest/PHPUnit):** testes `arch()` (`Domain` isolado, `strict_types`, sem `dd`/`dump`/`env()`), Unitários puros sem bootar o Laravel, e Feature (autorização, anti-N+1 com `preventLazyLoading()`, rate limit `429`, honeypot, `robots.txt` e `sitemap.xml`).
  - **Frontend:** testes de componente/unitários (Vitest/Jest/Livewire).
- **`iv-testar-qa` (Playwright):**
  - Testes E2E no navegador real (`tests/e2e/`) com Page Objects, seletores resilientes (`getByRole`/`getByLabel`), zero `waitForTimeout`, validação de fluxos de `docs/frontend/`, responsividade Desktop/Mobile, SEO no DOM real e bloqueio automático para `console.error`, `pageerror` e HTTP `500`.
- **Como pedir para a IA:**
  > *"Use `iv-testar` para cobrir a SPEC-001 e rodar toda a suíte."*
  > *"Use `iv-testar-qa` para validar os fluxos E2E com Playwright."*

### 4. Revisar (`iv-revisar`)
Use antes de abrir PR ou fazer merge.
- **O que faz:** audita o `git diff` classificando achados em `[BLOCKER]`, `[WARNING]` e `[SUGGESTION]` (vazamento de camadas, `strict_types`, `env()` fora de `config/`, PII em logs, N+1, XSS, headers HTTP, SEO, anti-bot, `if/elseif`, frontend monolítico) e executa Pint, PHPStan e lint/typecheck.
- **Como pedir para a IA:**
  > *"Use `iv-revisar` para auditar as alterações da branch atual."*

### 5. Preparar Deploy (`iv-deploy`)
Use antes de subir uma release para produção.
- **O que faz:** valida migrations seguras (Expand & Contract), `.env.example` vs `config/*.php`, build frontend/SSR, `robots.txt` e headers de segurança/SEO, monitoramento (Sentry/Horizon/Pulse), gera o runbook zero-downtime e lista os smoke tests pós-deploy.
- **Como pedir para a IA:**
  > *"Use `iv-deploy` para validar o preflight desta release."*

### 6. Versionar & Changelog (`iv-changelog`)
Use ao fechar a release.
- **O que faz:** analisa commits desde a última tag git e specs com status `Implemented`, calcula o próximo SemVer (`MAJOR.MINOR.PATCH`), atualiza `CHANGELOG.md`, marca as specs como `Released` e sugere o comando `git tag`.
- **Como pedir para a IA:**
  > *"Use `iv-changelog` para preparar a nova versão."*

---

## Estrutura esperada no projeto Laravel

```text
├── .agents/
│   ├── skills/               # Skills iv-* instaladas no workspace
│   └── rules/clean-code.md   # Regra always_on de Clean Code (nomenclatura, Enums, symbols, strict_types)
├── app/                      # Exclusivo do Laravel (Controllers, Requests, Policies, Providers, Console)
├── src/
│   └── {Modulo}/
│       ├── Core/             # Hexágono puro: UseCases, Entities/VOs, Enums e Ports/ (interfaces)
│       └── Adapters/         # Implementações: Persistence/ (Eloquent), Gateways/ (ACL), Messaging/
├── docs/
│   ├── specs/                # Especificações técnicas (SDD)
│   ├── frontend/             # Documentação de telas, fluxos e regras de UI
│   └── adr/                  # Architecture Decision Records
├── resources/js/             # Frontend desacoplado (Pages, Components, Composables/Hooks, Services, Types)
└── tests/                    # Arch, Unit, Feature e E2E
```

---

## Notas de Segurança: RLS & AppSec

A esteira aplica defesa em profundidade cobrindo **RLS (Row-Level Security)** e **AppSec (Application Security / OWASP)** em todas as etapas (`iv-planejar` → `iv-construir` → `iv-testar` → `iv-revisar` → `iv-deploy`):

### RLS (Row-Level Security) — Multi-Tenancy em PostgreSQL / Supabase e Alternativas em MySQL
- **PostgreSQL / Supabase (RLS nativo):** Além de `Policy`/`Gate` e filtros explícitos por `tenant_id` nos repositórios, habilite `ENABLE ROW LEVEL SECURITY` + `FORCE ROW LEVEL SECURITY` e `CREATE POLICY` usando `current_setting('app.current_tenant_id', true)`. Propague o tenant com `SET LOCAL` dentro da transação (nunca `SET` global) para evitar vazamento em **connection pools** ou **Laravel Octane / Horizon**, e garanta que o usuário de banco da app **não** possua `SUPERUSER` ou `BYPASSRLS`.
- **MySQL (não possui RLS nativo):** O isolamento é garantido na camada de aplicação e modelagem: `tenant_id` explícito em todas as `Ports`/repositórios, `Global Scope` (`TenantScope`) nos Models, chaves únicas e índices compostos iniciando por `tenant_id` (ex.: `UNIQUE(tenant_id, slug)`), ou **database/schema por tenant** (ex.: `stancl/tenancy`). Caso use Views com variáveis de sessão (`@tenant_id`), resete explicitamente entre requisições/jobs (Octane/pool) e restrinja o usuário MySQL apenas aos schemas da aplicação (sem `ALL PRIVILEGES ON *.*` / `SUPER`).

### AppSec (OWASP & Hardening)
- **Controle de acesso & IDOR:** Autorização obrigatória via `Policy`/`Gate` + escopo por usuário/tenant, com testes negativos (`403`/`404`).
- **Injection & Desserialização:** Proibição de interpolação em SQL bruto (`DB::raw`/`whereRaw` apenas com bindings), `unserialize()`, `exec()`/`shell_exec()` com input externo e `v-html`/`dangerouslySetInnerHTML`/`{!! !!}` sem sanitização.
- **SSRF & Webhooks:** Validação/bloqueio de IPs privados e metadata endpoints em URLs fornecidas pelo usuário, além de verificação de assinatura HMAC com `hash_equals()`.
- **Transporte, Sessão & Dependências:** Headers HTTP (`CSP`, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, HSTS), cookies `HttpOnly`/`Secure`/`SameSite`, uploads validados por MIME real + UUID em disco privado, zero PII em logs e auditoria de vulnerabilidades com `composer audit` / `npm audit`.

### Docker & Logs (`log-driver: local`)
Quando o projeto rodar em Docker, evite o driver padrão `json-file` sem rotação (ele cresce indefinidamente e enche o disco do servidor):

1. **Troque para o driver `local`** em `/etc/docker/daemon.json` (rotação nativa: 5 arquivos de 20 MB por container, comprimidos):
   ```json
   { "log-driver": "local" }
   ```
   *(Opcionalmente, defina `logging: { driver: "local" }` por serviço no `docker-compose.yml`.)*
2. **Recrie os containers** (a nova configuração só vale para containers criados depois; os antigos seguem sem limite):
   ```bash
   sudo systemctl restart docker && docker compose up -d --force-recreate
   ```
3. **Confira o que ficou** (deve retornar `local`, não `json-file`):
   ```bash
   docker inspect -f '{{.HostConfig.LogConfig.Type}}' app
   ```
