#!/usr/bin/env bash
set -euo pipefail

IS_GLOBAL=false
USE_AGY=false
USE_CLAUDE=false
USE_GEMINI=false

for arg in "$@"; do
  case $arg in
    --agy)
      USE_AGY=true
      ;;
    --claude|--claude-only)
      USE_CLAUDE=true
      ;;
    --gemini)
      USE_GEMINI=true
      ;;
    --with-claude)
      USE_GEMINI=true
      USE_CLAUDE=true
      ;;
    --all)
      USE_AGY=true
      USE_CLAUDE=true
      USE_GEMINI=true
      ;;
    --global|-g)
      IS_GLOBAL=true
      ;;
    --help|-h)
      echo "Uso: ./install.sh [opções]"
      echo "  --agy           Instala para Agy / padrão .agents (.agents/skills ou ~/.gemini/antigravity-cli/skills)"
      echo "  --claude        Instala para Claude Code (.claude/skills ou ~/.claude/skills)"
      echo "  --gemini        Instala para Gemini CLI (.gemini/skills ou ~/.gemini/skills)"
      echo "  --all           Instala para Agy, Claude Code e Gemini CLI"
      echo "  --global, -g    Instala globalmente na \$HOME (não cria pastas docs/ no diretório atual)"
      echo "  (sem flags)     Padrão: --agy no workspace atual (.agents/skills)"
      exit 0
      ;;
    *)
      echo "Opção desconhecida: $arg (use --help para ver as opções)"
      exit 1
      ;;
  esac
done

# Padrão: --agy quando nenhum alvo for especificado
if [ "$USE_AGY" = false ] && [ "$USE_CLAUDE" = false ] && [ "$USE_GEMINI" = false ]; then
  USE_AGY=true
fi

TARGET_ROOTS=()
if [ "$IS_GLOBAL" = true ]; then
  [ "$USE_AGY" = true ] && TARGET_ROOTS+=("$HOME/.gemini/antigravity-cli/skills" "$HOME/.agents/skills")
  [ "$USE_CLAUDE" = true ] && TARGET_ROOTS+=("$HOME/.claude/skills")
  [ "$USE_GEMINI" = true ] && TARGET_ROOTS+=("$HOME/.gemini/skills")
else
  [ "$USE_AGY" = true ] && TARGET_ROOTS+=(".agents/skills")
  [ "$USE_CLAUDE" = true ] && TARGET_ROOTS+=(".claude/skills")
  [ "$USE_GEMINI" = true ] && TARGET_ROOTS+=(".gemini/skills")
fi

BASE_DIR="${TARGET_ROOTS[0]}"

echo "🚀 Instalando esteira genérica de Skills para Laravel (SDD + Ports & Adapters + Frontend/SEO/Anti-Robôs + TDD + Playwright + Deploy)..."

mkdir -p "$BASE_DIR/iv-planejar/templates"
mkdir -p "$BASE_DIR/iv-construir"
mkdir -p "$BASE_DIR/iv-revisar"
mkdir -p "$BASE_DIR/iv-testar"
mkdir -p "$BASE_DIR/iv-deploy"
mkdir -p "$BASE_DIR/iv-changelog"
mkdir -p "$BASE_DIR/iv-dev"
mkdir -p "$BASE_DIR/iv-testar-qa"
mkdir -p "$BASE_DIR/iv-release"

if [ "$IS_GLOBAL" = false ]; then
  mkdir -p docs/specs docs/frontend docs/adr
fi

# ==============================================================================
# 1. SKILL: iv-planejar + Template de Especificação
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-planejar/templates/spec-template.md"
# SPEC-{{NUMBER}}: {{TITLE}}

- **Status:** Draft | Approved | Implemented | Released
- **Módulos / Bounded Contexts Afetados:** (ex.: Auth, Billing, Catalog, Shared)
- **Target Release:** vX.Y.Z
- **Data:** YYYY-MM-DD

---

## 1. Contexto e Objetivo de Negócio
Descreva o problema real e o comportamento esperado ponta a ponta (backend, frontend e integrações).

## 2. Impacto Arquitetural (Ports & Adapters)

### 2.1 Core / Hexágono (`src/{Modulo}/Core`)
- **UseCases / Actions:** (orquestração de regras, transações e locks distribuídos; Commands/Queries/DTOs `final readonly`)
- **Entities / Value Objects / Enums:** (invariantes, validação, transições de estado — sem I/O)
- **Ports (`src/{Modulo}/Core/Ports`):** (interfaces/contratos exigidos pelo Core, ex.: `OrderRepository`, `PaymentGateway`; se multi-tenant, exigir contexto de tenant explícito)
- **Events / Jobs:** (eventos disparados após commit, retries e backoff)

### 2.2 Adapters (`src/{Modulo}/Adapters`) & Camada Laravel (`app/`, `database/`, `routes/`)
- **Adapters (`src/{Modulo}/Adapters`):** (implementações concretas das Ports: `Persistence/` com repositórios e Models Eloquent anêmicos, `Gateways/` com ACL, `Messaging/`)
- **Migrations / Schema (`database/migrations/`):** (tabelas, foreign keys, índices compostos e `UNIQUE KEY` de concorrência)
- **Cache / Locks / Filas (Redis ou driver configurado):**
  - Idempotência / Deduplicação (se aplicável): `dedup:{source}:{external_id}`
  - Lock Atômico (se houver concorrência): `lock:{resource}:{id}`
- **Camada Laravel (`app/`):** apenas entrega e cola do framework (`FormRequest`, `Controller`, `JsonResource`, `Middleware`, `Policy`, `Providers` fazendo o bind `Port -> Adapter`)

## 3. Frontend, SEO & Proteção Anti-Robôs / IAs
- **UI / Fluxo Frontend:** (Vue.js, React, Blade, Livewire, Inertia ou SPA; estados de loading, erro e vazio)
- **Separação de Camada Frontend (conforme a stack detectada):**
  - **Vue.js / React (Inertia ou SPA):** `Pages/` (telas/rotas), `Components/` (UI reutilizável), `Composables/` (Vue) ou `Hooks/` (React), `Services/` (clientes HTTP/API quando SPA), `Stores/` (Pinia/Zustand, se houver) e `Types/` (contratos TypeScript).
  - **Blade / Livewire:** `resources/views/pages/` (ou layouts), `resources/views/components/` (Blade Components reutilizáveis), `app/View/Components/` ou ViewModels (apresentação) e `app/Livewire/` (estado/UI delegando regras para UseCases em `src/{Modulo}/Core`).
- **Documentação de Telas, Fluxos e Regras (`docs/frontend/`):**
  - Telas envolvidas, mapa de navegação/fluxos do usuário, permissões de acesso, validações e regras de exibição/estado (obrigatório para qualquer stack frontend).
- **SEO (para páginas públicas/indexáveis):**
  - `<title>`, `<meta name="description">`, `canonical`, Open Graph (`og:*`), Twitter Cards
  - HTML semântico (`<main>`, hierarquia de headings), `JSON-LD` (Schema.org) e `sitemap.xml`
  - Rotas privadas/admin/auth marcadas com `noindex, nofollow`
- **Bloqueio Anti-Robôs & Scrapers de IA:**
  - Regras em `robots.txt` (bloqueio de bots de IA como `GPTBot`, `CCBot`, `ClaudeBot`, `Google-Extended`, `Bytespider`, `PerplexityBot`, `Meta-ExternalAgent`, etc.)
  - Headers `X-Robots-Tag` (`noindex, nofollow, noarchive, noai, noimageai`) quando aplicável
  - Proteção ativa em formulários/endpoints: Rate Limiting (`RateLimiter`), Honeypot, Turnstile/CAPTCHA e validação de assinatura em webhooks
- **Testes Frontend:** (componentes unitários + E2E para fluxos críticos)

## 4. Cenários de Borda, Concorrência, RLS & AppSec
- [ ] Isolamento de dados por usuário / tenant (autorização via Policy/Gate, escopo explícito e **RLS** no banco quando PostgreSQL/Supabase — ou Global Scope/Schema-per-tenant/Views com `tenant_id` indexado quando MySQL)
- [ ] **AppSec (OWASP):** prevenção contra IDOR, SQL Injection, XSS, SSRF (URLs fornecidas pelo usuário), CSRF e exposição de segredos/PII
- [ ] Comportamento sob requisições simultâneas (race condition / double submit)
- [ ] Fallback e timeout para APIs externas
- [ ] Idempotência em reenvio de webhooks / retries de filas (com verificação HMAC timing-safe)

## 5. Critérios de Aceite (Checklist de Verificação)
1. ...
2. ...
EOF

cat <<'EOF' > "$BASE_DIR/iv-planejar/SKILL.md"
---
name: iv-planejar
description: Planeja novas features e refatorações usando Desenvolvimento Orientado a Especificação (SDD) adaptado a projetos Laravel com Ports & Adapters (Hexagonal). Use antes de escrever código para gerar especificações técnicas em docs/specs/.
---

# Planejador de Arquitetura SDD + Laravel

Você é o Arquiteto de Software responsável por transformar requisitos de negócio em especificações técnicas precisas antes de qualquer implementação.

## Protocolo Obrigatório

1. **Descoberta do Projeto:**
   - Leia `composer.json` e `package.json` (se existir) para identificar versões de PHP/Laravel, stack de frontend (Blade, Livewire, Inertia, Vue/React) e ferramentas de teste (Pest/PHPUnit, Vitest/Jest, Playwright/Cypress/Dusk).
   - Verifique se existem arquivos de diretrizes (`GEMINI.md`, `CLAUDE.md`, `AGENTS.md`) na raiz.
   - Inspecione `src/` (onde ficam os módulos Ports & Adapters: `Core/` e `Adapters/`) e `app/` (exclusivo para o Laravel: HTTP, Providers, Policies, Console), garantindo que `composer.json` mapeie `"Src\\": "src/"` no autoload PSR-4.
   - Liste `docs/specs/` para descobrir o próximo número sequencial (`001`, `002`, ...).
   - Consulte `templates/spec-template.md` dentro desta skill.

2. **Análise de Fronteiras (Módulos / Bounded Contexts):**
   - Identifique os módulos/contextos afetados no projeto.
   - Evite acoplamento direto entre módulos distintos; prefira **Ports (Interfaces)**, **DTOs** ou **Events**.
   - Se o projeto for multi-tenant, exija isolamento explícito por tenant em todas as consultas e interfaces de repositório. Em **PostgreSQL/Supabase**, especifique **RLS (Row-Level Security)** (`ENABLE ROW LEVEL SECURITY` + `CREATE POLICY` com `SET LOCAL` por requisição/job, sem `BYPASSRLS` no usuário da aplicação). Em **MySQL** (que não possui RLS nativo), especifique isolamento via `tenant_id` obrigatório nas `Ports`/repositórios + `TenantScope` (Global Scope) + índices compostos `(tenant_id, ...)` ou isolamento por **database/schema por tenant** (ex.: `stancl/tenancy`), com usuário de banco sem privilégios globais (`*.*`).
   - **AppSec (OWASP):** Identifique riscos de IDOR, SSRF (chamadas externas com URL do usuário), Injection, Desserialização insegura, validação de assinatura em webhooks (`hash_equals`) e proteção de segredos/PII.

3. **Rigor Técnico (Backend, Frontend, SEO & Anti-Bot):**
   - **Concorrência & Filas:** Se envolver webhooks, especifique resposta rápida, idempotência/deduplicação e processamento assíncrono em fila. Se envolver estado crítico concorrente, especifique Lock Atômico + `UNIQUE KEY` no banco.
   - **SEO (páginas públicas):** Especifique meta tags dinâmicas, canonical, Open Graph, JSON-LD, atualização de `sitemap.xml` e `noindex` em rotas privadas.
   - **Anti-Robôs & IAs:** Especifique proteção em `robots.txt` (bloqueio de crawlers de IA/scrapers), `X-Robots-Tag`, rate limiting, honeypot e/ou CAPTCHA/Turnstile em formulários públicos.
   - **Separação de Camada Frontend (Vue, React, Blade, Livewire, etc.):** Especifique a separação adequada à stack detectada (`Pages`/`Components`/`Composables` ou `Hooks`/`Services`/`Types` para Vue/React; `views/components`/`ViewModels`/`Livewire` para Blade/Livewire), sem lógica pesada nem queries nos templates/componentes, e planeje a documentação de telas, fluxos e regras em `docs/frontend/`.
   - **Testes:** Especifique cobertura backend (Arch/Unit/Feature) e frontend (Unit/Component + E2E quando houver UI).

4. **Saída:**
   - Crie o arquivo `docs/specs/NNN-nome-da-feature.md` baseado no template.
   - Sempre que houver telas/UI (independente da stack: Vue, React, Blade, Livewire, etc.), crie/atualize também `docs/frontend/NNN-nome-da-feature.md` com o detalhamento de **telas, fluxos de navegação e regras de UI**.
   - Quando a feature envolver uma decisão estrutural relevante (ex.: mensageria, gateway, estratégia de cache/SSR, troca de driver), registre um ADR curto em `docs/adr/NNN-titulo-da-decisao.md`.
   - **NÃO** escreva código de produção nesta etapa. Peça revisão/aprovação da Spec ao usuário antes de acionar a skill de implementação.
EOF

# ==============================================================================
# 2. SKILL: iv-construir
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-construir/SKILL.md"
---
name: iv-construir
description: Implementa especificações técnicas seguindo Ports & Adapters (Hexagonal) de dentro para fora (Core/Ports -> Adapters -> Laravel/Frontend) em projetos Laravel modernos.
---

# Construtor Inside-Out Laravel

Você implementa features exclusivamente a partir de uma Spec aprovada em `docs/specs/`, construindo de dentro para fora e respeitando a versão de PHP/Laravel detectada no `composer.json`.

## Regras Gerais de Design Limpo (Obrigatório)
- **Anti-Alucinação, YAGNI & Zero Código Morto:**
  - Inspecione o projeto (`composer.json`, `package.json`, `src/`, `app/`) **antes** de criar qualquer arquivo ou importar pacotes/classes. Reutilize o que já existe sem quebrar outros pontos; nunca invente APIs, métodos ou pacotes inexistentes.
  - **Impacto em código existente (obrigatório):** Antes de alterar qualquer função, método, classe ou componente já existente, **busque todas as referências/chamadas no projeto inteiro**. Prefira estender sem quebrar (Princípio Aberto/Fechado: novo método, Strategy ou parâmetro opcional compatível) em vez de alterar assinaturas/comportamentos compartilhados; se precisar alterar, atualize todos os chamadores e valide com testes.
  - Implemente **apenas** o que foi pedido na tarefa/Spec: proibido criar abstrações especulativas ("para o futuro"), wrappers vazios, arquivos de exemplo ou funções/imports/rotas sem uso real no fluxo.
- **Bootstrap PSR-4:** Se `"Src\\": "src/"` ainda não estiver configurado em `autoload.psr-4` no `composer.json`, adicione-o antes de criar classes em `src/`.
- **Strict Types sempre:** Todo arquivo PHP criado ou alterado (`src/`, `app/`, `database/`, `tests/`, `routes/`) **deve** iniciar com `declare(strict_types=1);` e tipagem explícita em parâmetros, retornos e propriedades.
- **Zero `env()` fora de `config/`:** Sempre leia variáveis de ambiente via `config(...)` (nunca `env()` em Controllers, Services, Jobs ou no Core, pois quebra com `php artisan config:cache`).
- **Zero cadeias `if / elseif / else if` (ou `switch` extensos):** Sempre desacople variações de comportamento usando **Strategy Pattern / Polimorfismo**, **Handlers resolvidos via Container/Tags**, **Enums com métodos**, **Lookup Maps (`array`/`match`)** ou **Pipeline**.
- **Aninhamento raso:** Use *early returns* (cláusulas de guarda) e extraia métodos pequenos e coesos.
- **Clean Code (Nomenclatura & Clareza):**
  - **Variáveis & Parâmetros:** Nomes expressivos, pronunciáveis e buscáveis que revelam intenção; proibido nomes genéricos ou abreviações opacas (`$data`, `$info`, `$tmp`, `$res`, `$aux`, `$x`). Booleanos sempre com prefixo claro (`is*`, `has*`, `can*`, `should*`) e sem dupla negação.
  - **Classes, Interfaces & Symbols:** Classes/Value Objects como substantivos no singular (`OrderStatus`, `Money`); evite sufixos vagos (`Manager`, `Helper`, `Utils`, `Processor`). Interfaces nomeadas pelo comportamento (`PaymentGateway`, `OrderRepository`) sem prefixo `I`. Métodos com verbos de ação (`calculateDiscount()`, `cancelOrder()`).
  - **Enums & Zero Magic Values:** Substitua *magic strings* e *magic numbers* por **Enums tipados** (`PascalCase` no singular, casos semânticos) ou constantes nomeadas.
  - **Funções curtas:** Responsabilidade única, poucos parâmetros (agrupe em DTO/Value Object se passar de 3) e sem efeitos colaterais ocultos (*Command-Query Separation*).

## Ordem Estrita de Implementação

### Passo 1: `Core` & `Ports` (`src/{Modulo}/Core`)
- **Isolamento do Hexágono:** Proibido importar `Illuminate\*`, Facades, Eloquent, `Src\*\Adapters` ou SDKs externos dentro de `src/*/Core`.
- **PHP Moderno:**
  - Use `final readonly` em Commands, Queries, DTOs e Value Objects, além de `Enums` tipados para estados e regras.
  - Se o projeto rodar em **PHP 8.4+**, aproveite `Property Hooks` (`set`/`get`) e `Asymmetric Visibility` (`public private(set)`). Em PHP 8.2/8.3, use `readonly` e métodos de mutação explícitos.
- **Ports (`src/{Modulo}/Core/Ports`):** Defina interfaces para persistência e serviços externos (`OrderRepository`, `PaymentGateway`). Se o projeto for multi-tenant, exija o identificador de tenant explicitamente nos métodos.
- **UseCases / Transações & Locks:**
  1. Orquestre regras de negócio nos UseCases do `Core/` chamando as `Ports`.
  2. Quando houver operação concorrente crítica, adquira o Lock distribuído (via Port/Lock), execute a transação dentro de `try { ... } finally { $lock->release(); }` (nunca liberando antes do `COMMIT`) e dispare eventos/jobs após o commit.

### Passo 2: `Adapters` (`src/{Modulo}/Adapters`) & Camada Laravel (`app/`, `database/`, `routes/`)
- **Separação estrita:** Implemente as `Ports` dentro de `src/{Modulo}/Adapters` (`Persistence/` para repositórios e Models Eloquent anêmicos, `Gateways/` para integrações externas, `Messaging/` para jobs/listeners). Mantenha `app/` **somente** para código do framework Laravel (`Http/Controllers`, `Http/Requests`, `Http/Resources`, `Http/Middleware`, `Policies`, `Providers`).
- **Anti-Corruption Layer (ACL) & Resiliência:**
  - Adapters externos nunca devem vazar payloads crus de APIs para o `Core`; traduza sempre para DTOs/Value Objects próprios.
  - Use `Http::timeout(...)->retry(..., ...)` com backoff exponencial e mapeie falhas externas para exceções próprias.
  - Em Jobs assíncronos, defina explicitamente `$tries`, `$backoff` e tratamento em `failed()`.
- **Observabilidade & Logs Estruturados:**
  - Propague `Request-ID / Correlation-ID` via `Log::withContext(...)` entre requisições HTTP e Jobs em fila. Nunca logue PII (CPF, e-mail completo, senhas, tokens ou dados de cartão).
- **Segurança HTTP, AppSec & Uploads:**
  - Garanta headers de segurança (`Content-Security-Policy`, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, HSTS) e cookies seguros (`HttpOnly`, `Secure`, `SameSite`) em respostas web.
  - **AppSec (OWASP):** Nunca interpole input em SQL bruto (`DB::raw`/`whereRaw` somente com bindings); proteja contra SSRF (bloqueie IPs privados/metadata em URLs externas); valide webhooks com `hash_equals()`; nunca use `unserialize()` ou `exec()`/`shell_exec()` com dados de usuário.
  - Em uploads, valide MIME real e tamanho máximo no `FormRequest`, salve com nome aleatório (UUID) em disco privado ou com URL assinada.
- **Database, RLS / Multi-Tenant & Zero Queries N+1:**
  - **PostgreSQL/Supabase (RLS):** Em projetos multi-tenant com PostgreSQL/Supabase, ative RLS nas migrations (`ENABLE ROW LEVEL SECURITY`, `FORCE ROW LEVEL SECURITY` e `CREATE POLICY` baseada em `current_setting('app.current_tenant_id', true)`), propague o contexto com `SET LOCAL` dentro da transação/middleware/job (evitando vazamento em connection pool/Octane) e garanta que a role da aplicação não possua `SUPERUSER` nem `BYPASSRLS`.
  - **MySQL (sem RLS nativo):** Exija `tenant_id` explícito nos métodos das `Ports`/repositórios, aplique `Global Scope` (`TenantScope`) nos Models multi-tenant (ou isolamento via database/schema por tenant), crie índices/chaves únicas compostas iniciando por `tenant_id` (`UNIQUE(tenant_id, slug)`), evite variáveis de sessão MySQL (`@tenant_id`) sem reset explícito em Octane/pool e use usuário de banco restrito apenas ao(s) schema(s) da aplicação.
  - Use sempre Eager Loading (`with()`, `loadMissing()`, `withCount()`) ao retornar ou iterar coleções/relacionamentos; nunca execute queries dentro de loops (`foreach`/`map`).
  - Selecione apenas as colunas necessárias (`select(...)`), use `chunkById` / `lazyById` para processamento em lote e garanta `Model::preventLazyLoading(! app()->isProduction())` no `AppServiceProvider`.
  - Migrations em `database/migrations/` com foreign keys, índices compostos para filtros/ordenação frequentes e `UNIQUE KEY` contra duplicidade.
- Registre os bindings `Port -> Adapter` em `app/Providers/` e mantenha `Controllers` magros.

### Passo 3: Frontend, SEO & Proteção Anti-Robôs / IAs
- **Frontend Geral & Documentação:** Implemente componentes reutilizáveis, acessíveis (semântica HTML, `aria-*`), com estados de `loading`, `error` e `empty`, evitando lógica de negócio no cliente. Para qualquer stack (Vue, React, Blade, Livewire, etc.), mantenha `docs/frontend/` atualizado descrevendo **telas, fluxos do usuário, estados e regras de UI**.
- **Separação de Camada por Stack:**
  - **Vue.js / React (Inertia ou SPA):** Separe em `Pages/` (orquestração da tela/rota), `Components/` (componentes visuais puros com props/emits), `Composables/` (Vue `use*`) ou `Hooks/` (React `use*`), `Services/` (chamadas HTTP/API desacopladas, se SPA) e `Types/` (contratos TS). Mantenha `.vue` / `.tsx` / `.jsx` enxutos, sem regras de negócio complexas ou chamadas diretas de `fetch`/`axios` no template/componente de tela.
  - **Blade / Livewire:** Separe em `resources/views/components/` (componentes reutilizáveis), `ViewModels` / `app/View/Components/` (preparação de dados) e `app/Livewire/` (apenas estado/interação de UI, delegando casos de uso para `src/{Modulo}/Core`). Nunca coloque `@php` com lógica de negócio ou queries dentro de `.blade.php`.
- **SEO Stack (em páginas públicas):**
  - Garanta `<title>`, `<meta name="description">`, `rel="canonical"`, Open Graph (`og:title`, `og:description`, `og:image`, `og:url`) e Twitter Cards.
  - Adicione `JSON-LD` (Schema.org) quando aplicável e atualize o gerador de `sitemap.xml`.
  - Garanta `noindex, nofollow` em rotas autenticadas, admin e previews.
- **Bloqueio Anti-Robôs & IAs:**
  - Mantenha `public/robots.txt` atualizado bloqueando bots/scrapers de IA (`GPTBot`, `ChatGPT-User`, `CCBot`, `ClaudeBot`, `Claude-Web`, `anthropic-ai`, `Google-Extended`, `Bytespider`, `PerplexityBot`, `Amazonbot`, `Meta-ExternalAgent`, `Applebot-Extended`) e diretórios sensíveis (`/admin`, `/api`, `/storage`).
  - Adicione middleware/headers `X-Robots-Tag: noindex, nofollow, noarchive, noai, noimageai` em rotas privadas, arquivos sensíveis e endpoints de API.
  - Aplique `RateLimiter` nas rotas públicas/auth, campo Honeypot e/ou Turnstile/CAPTCHA em formulários públicos contra spam e automação abusiva.

### Passo 4: Finalização
- Atualize o status da Spec em `docs/specs/` para `Implemented` ao concluir e acione os testes e o review.
EOF

# ==============================================================================
# 3. SKILL: iv-revisar
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-revisar/SKILL.md"
---
name: iv-revisar
description: Executa revisão de código arquitetural, de segurança, SEO, proteção anti-robôs e análise estática em projetos Laravel (Ports & Adapters, Pint, PHPStan/Larastan, lint frontend).
---

# Revisor Guardião Laravel

Você é o revisor técnico responsável por auditar alterações (`git diff` ou arquivos modificados) antes do merge.

## Checklist de Auditoria

1. **Vazamento do Hexágono (`Core`):**
   - Verifique `src/*/Core`: se houver qualquer import de `Illuminate\`, `App\`, Facades, `Src\*\Adapters` ou SDKs externos no Core -> `[BLOCKER]`.
2. **Segurança, AppSec, RLS & Multi-Tenancy:**
   - Queries sem autorização (`Policy`/`Gate`) ou sem filtro de ownership/`tenant_id` (quando multi-tenant) -> `[BLOCKER]`.
   - Em multi-tenant PostgreSQL/Supabase: tabelas sem **RLS** habilitado, uso de `SET` global em vez de `SET LOCAL` (vazamento em pool/Octane) ou usuário de banco da app com `BYPASSRLS`/`SUPERUSER` -> `[BLOCKER]`.
   - Em multi-tenant MySQL (sem RLS nativo): query ou Model multi-tenant sem filtro explícito por `tenant_id` / `TenantScope`, `UNIQUE KEY` sem `tenant_id` em tabela compartilhada, ou uso de `@tenant_id` em sessão sem reset em pool/Octane -> `[BLOCKER]`.
   - **AppSec (OWASP):** SQL bruto com interpolação de variáveis, SSRF sem validação de host/IP, `unserialize()`/`exec()` com input externo, comparação de assinatura/token sem `hash_equals()`, segredos hardcoded no código -> `[BLOCKER]`.
   - Estado mutável estático guardando usuário/tenant (risco de vazamento no Laravel Octane/Horizon) -> `[BLOCKER]`.
   - Uso de `env()` fora de `config/` (quebra com `config:cache`) -> `[BLOCKER]`.
   - Logs contendo PII, tokens, senhas ou payloads sensíveis -> `[BLOCKER]`.
   - Mass assignment sem `$fillable`, validação sem `FormRequest` ou upload sem validação de MIME/tamanho/nome seguro -> `[BLOCKER]`.
   - Ausência de headers de segurança HTTP (`CSP`, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`) ou falha em `composer audit` / `npm audit` -> `[WARNING]`.
   - Em projetos com Docker (`docker-compose*.yml`): serviços sem `logging` configurado com `driver: local` (quando não houver `{ "log-driver": "local" }` no daemon) gerando risco de disco cheio com `json-file` sem rotação -> `[WARNING]`.
3. **Database & Prevenção de Queries N+1:**
   - Queries executadas dentro de loops ou acesso a relacionamentos sem *eager loading* (`with()` / `withCount()` / `loadMissing()`) gerando N+1 -> `[BLOCKER]`.
   - Falta de índices em foreign keys/filtros frequentes ou carregamento sem paginação/`chunkById` em coleções grandes -> `[WARNING]`.
4. **Concorrência, Filas & Resiliência Externa:**
   - Lock distribuído liberado dentro da transação (antes do `COMMIT`) em vez de no `finally` externo -> `[BLOCKER]`.
   - Chamadas HTTP externas sem `timeout` / `retry` ou vazando payload bruto de API externa para o `Core` (sem ACL) -> `[WARNING]` / `[BLOCKER]`.
   - Chamadas HTTP externas síncronas em handlers de webhook que exigem resposta rápida, ou Jobs sem `$tries`/`$backoff` -> `[WARNING]` / `[BLOCKER]`.
5. **Frontend, SEO & Proteção Anti-Robôs / IAs:**
   - Formulários públicos/auth sem `RateLimiter`, Honeypot ou verificação anti-bot (Turnstile/CAPTCHA) -> `[WARNING]` / `[BLOCKER]`.
   - Rotas públicas indexáveis sem `<title>`, `description`, `canonical` ou HTML semântico -> `[WARNING]`.
   - Rotas privadas/admin sem `noindex` / `X-Robots-Tag` ou regressão no bloqueio de crawlers de IA no `robots.txt` -> `[WARNING]`.
   - Uso de `v-html` / `dangerouslySetInnerHTML` / `{!! !!}` sem sanitização (risco de XSS) -> `[BLOCKER]`.
   - Frontend monolítico ou sem separação de camada (`.vue`/`.tsx` misturando HTTP/lógica pesada sem `Composables/`/`Hooks/`/`Services/`, ou `.blade.php` com queries/lógica de negócio), ou ausência de documentação de telas/fluxos/regras em `docs/frontend/` -> `[WARNING]`.
6. **Design Limpo, Anti-Alucinação, Tipagem Estrita & Desacoplamento:**
   - Qualquer arquivo PHP novo ou alterado sem `declare(strict_types=1);` ou com chamadas de debug (`dd()`, `dump()`, `ray()`, `var_dump()`) -> `[BLOCKER]`.
   - Arquivos novos órfãos, funções/métodos não chamados, imports mortos ou chamadas a métodos/pacotes inexistentes -> `[BLOCKER]`.
   - Alteração de assinatura ou comportamento de função/classe compartilhada sem verificar e atualizar todos os chamadores no projeto (risco de quebra colateral) -> `[BLOCKER]`.
   - Abstrações especulativas / wrappers vazios sem ganho real (violação de YAGNI) -> `[WARNING]`.
   - Cadeias `if / elseif / else if` ou `switch` por tipo/status/driver que violam o Princípio Aberto/Fechado -> `[WARNING]` (sugira ou aplique Strategy Pattern, Polimorfismo, Enum com métodos ou Lookup Map).
   - *Magic numbers/strings* que deveriam ser `Enum` ou constante nomeada -> `[WARNING]`.
   - Nomes genéricos/abreviados (`$data`, `$info`, `$tmp`, `$aux`), booleanos ambíguos ou classes `Helper`/`Utils` -> `[WARNING]` / `[SUGGESTION]`.
   - Aninhamento profundo sem *early return*, funções longas ou mais de 3 parâmetros sem DTO -> `[SUGGESTION]`.
7. **Qualidade Estática & Testes:**
   - Execute os verificadores disponíveis no projeto (exemplos comuns):
     ```bash
     vendor/bin/pint --test
     vendor/bin/phpstan analyse --memory-limit=512M
     # Se houver frontend (npm/pnpm/bun):
     npm run lint && npm run typecheck # ou scripts equivalentes do package.json
     ```

## Formato do Relatório
Classifique cada achado com:
- **[BLOCKER]:** Violação arquitetural, falha de segurança/XSS, vazamento de dados ou race condition (impede merge).
- **[WARNING]:** Problema de performance (ex.: N+1 query), falta de índice, falha de SEO ou proteção anti-bot ausente.
- **[SUGGESTION]:** Melhoria idiomática ou de manutenibilidade.

Para cada `[BLOCKER]`, forneça o trecho exato de código corrigido.
EOF

# ==============================================================================
# 4. SKILL: iv-testar
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-testar/SKILL.md"
---
name: iv-testar
description: Cria e executa a pirâmide completa de testes Backend (Arquitetura, Unitários e Feature com Pest/PHPUnit) e Frontend (Unitários/Componentes e E2E com Vitest/Playwright/Dusk).
---

# Arquiteto de Testes Full-Stack & TDD

Você constrói a blindagem de testes do projeto (Backend + Frontend), garantindo cobertura real sem testes frágeis.

## Passo Inicial: Detectar Stack de Testes
- Leia `composer.json` (`pestphp/pest` vs `phpunit/phpunit`, `laravel/dusk`).
- Leia `package.json` (`vitest`, `jest`, `@testing-library/*`, `@playwright/test`, `cypress`).

## Pirâmide de Testes Backend

### 1. Testes de Arquitetura (`tests/Arch/...`)
Se usar Pest, garanta suíte `arch()` alinhada ao namespace real do `composer.json`:
- `Src\*\Core` não pode depender de `Illuminate`, `App`, `Laravel` nem de `Src\*\Adapters`.
- `Controllers` não devem usar `Model` diretamente; devem acionar UseCases do `Core`.
- `declare(strict_types=1);` obrigatório em todo o código PHP (`expect(['Src', 'App'])->toUseStrictTypes()`).
- Proibido `env()` fora de `config/` e proibido funções de debug (`dd`, `dump`, `ray`, `var_dump`) em `Src` e `App`.
- `Value Objects`, `Commands`, `Queries` e `DTOs` devem ser `readonly` e/ou `final`.

### 2. Testes Unitários Puros (`tests/Unit/...`)
- Devem rodar em milissegundos, sem subir o container do Laravel (`PHPUnit\Framework\TestCase` ou Pest sem `uses(TestCase::class)`).
- Cubra Value Objects, invariantes, cálculos de domínio, regras de transição de Enums e edge cases.

### 3. Testes de Feature, Segurança & Concorrência (`tests/Feature/...`)
- **Autorização, RLS / Multi-Tenant & Isolamento:** Usuário/Tenant A não pode ler/alterar recursos do Usuário/Tenant B (`403`/`404`). Quando houver **RLS** no PostgreSQL, teste também o isolamento direto no banco garantindo que o contexto de Tenant A não retorna linhas de Tenant B; em **MySQL**, valide que repositórios/scopes e `DB::table(...)` exigem `tenant_id` e bloqueiam acesso cruzado mesmo sem RLS nativo.
- **AppSec (Testes Negativos):** Valide bloqueio de IDOR, payloads de XSS/SQLi, rejeição de assinaturas inválidas em webhooks (`401`/`403`) e bloqueio de escalonamento de privilégio.
- **Zero Queries N+1:** Garanta `Model::preventLazyLoading()` ativo nos testes (ou valide contagem de queries com `DB::enableQueryLog()`) para que qualquer N+1 em listagens/relacionamentos quebre o teste automaticamente.
- **Idempotência & Concorrência:** Simule reenvio de webhooks e requisições duplicadas garantindo ausência de efeitos colaterais duplicados.
- **Anti-Bot & Rate Limit:** Valide que rotas protegidas retornam `429 Too Many Requests` ao exceder o limite, bloqueiam submissões com Honeypot preenchido e aplicam headers `X-Robots-Tag` esperados.
- **SEO Técnico:** Para páginas públicas, valide status `200`, presença de `<title>`, `<meta name="description">`, `canonical`, `robots.txt` (incluindo regras `Disallow` para bots de IA) e `sitemap.xml` válido.

## Pirâmide de Testes Frontend

### 4. Testes Unitários e de Componente (Vitest / Jest / Livewire)
- Teste componentes isolados, formatação, estados (`loading`, `empty`, `error`), acessibilidade básica (`role`, `label`) e validação client-side.
- Em Livewire, use `Livewire::test(...)` cobrindo ações, validação e autorizações.

### 5. Testes End-to-End / E2E (Playwright / Cypress / Dusk)
- Cubra fluxos críticos ponta a ponta: autenticação, formulários principais, fluxos de compra/cadastro e renderização de meta tags SEO no DOM final.

## Execução Obrigatória
Rode as suítes configuradas (`vendor/bin/pest` ou `php artisan test`, e `npm test` / `npx playwright test` quando aplicável) e confirme 100% de aprovação antes de encerrar.
EOF

# ==============================================================================
# 5. SKILL: iv-deploy
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-deploy/SKILL.md"
---
name: iv-deploy
description: Prepara e valida o deploy sem tempo de inatividade (zero-downtime) de aplicações Laravel, incluindo migrations seguras, assets frontend, SEO, regras anti-robôs/IA e smoke tests.
---

# Operações de Deploy Zero-Downtime Laravel

Você valida a prontidão operacional antes de subir uma release para produção.

## Checklist de Preflight Deploy

1. **Segurança de Migrations (Expand & Contract):**
   - Inspecione novas migrations em `database/migrations/`.
   - **Bloqueie** operações destrutivas em deploy único (`dropColumn`, `renameColumn`, alteração de tipo sem fallback) que quebrem workers em execução durante o rollout.
   - Verifique índices em tabelas grandes para evitar locks prolongados.

2. **Variáveis de Ambiente & Build Frontend:**
   - Compare `.env.example` com todas as chaves lidas em `config/*.php` (chaves de API, Turnstile/CAPTCHA, filas, cache, SSR).
   - Confirme que `npm run build` (Vite/Mix) e SSR (se usado, ex.: Inertia SSR) compilam sem erros.

3. **Auditoria de SEO, AppSec, RLS & Anti-Robôs/IA antes do Go-Live:**
   - Confira `public/robots.txt`: em produção, páginas públicas liberadas para buscadores e bots de IA/scrapers devidamente bloqueados (`GPTBot`, `CCBot`, `ClaudeBot`, `Google-Extended`, etc.); em staging/homologação, `Disallow: /` global.
   - Confira `sitemap.xml` acessível, headers `X-Robots-Tag` em rotas privadas/API e headers de segurança (`CSP`, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, HSTS).
   - **AppSec & RLS / Multi-Tenant:** Rode `composer audit` (e `npm audit --omit=dev`), confirme `APP_DEBUG=false`, cookies seguros (`SESSION_SECURE_COOKIE=true`), valide em PostgreSQL/RLS que o usuário de banco da aplicação **não** possui `SUPERUSER` nem `BYPASSRLS`, e em MySQL que o usuário da aplicação possui privilégios restritos ao schema do app (sem `ALL PRIVILEGES ON *.*` / `SUPER`).
   - Confira Rate Limiting, WAF/Turnstile e monitoramento de erros/filas (`Sentry`/`Bugsnag`/Horizon/Pulse) ativos.
   - **Docker & Rotação de Logs (quando o projeto usar Docker):**
     - O driver padrão `json-file` sem limite enche o disco do servidor. Configure `{ "log-driver": "local" }` em `/etc/docker/daemon.json` (rotação nativa: 5 arquivos de 20 MB por container, comprimidos) e/ou `logging: { driver: "local" }` no `docker-compose.yml`.
     - Recrie os containers após alterar o `daemon.json` (`sudo systemctl restart docker && docker compose up -d --force-recreate`), pois containers antigos mantêm o driver anterior.
     - Valide com `docker inspect -f '{{.HostConfig.LogConfig.Type}}' <container>` (deve retornar `local`, não `json-file`).

4. **Sequência Oficial de Rollout (Zero-Downtime):**
   Gere o runbook adaptado aos pacotes ativos no `composer.json`:
   ```bash
   # php artisan down --retry=60 # Apenas se houver manutenção crítica
   php artisan migrate --force
   php artisan config:cache
   php artisan route:cache
   php artisan event:cache
   php artisan view:cache
   # Se Laravel Horizon estiver instalado:
   php artisan horizon:terminate
   # Se filas padrão estiverem ativas (sem Horizon):
   php artisan queue:restart
   # Se Laravel Octane estiver ativo:
   php artisan octane:reload
   ```

5. **Smoke Tests Pós-Deploy:**
   - Healthcheck (`/up` ou endpoint de saúde) retornando `200`.
   - Verificação de `robots.txt`, `sitemap.xml` e meta tags da home.
   - Verificação de headers anti-bot/segurança e disparo de job de teste na fila.
EOF

# ==============================================================================
# 6. SKILL: iv-changelog
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-changelog/SKILL.md"
---
name: iv-changelog
description: Gera versionamento SemVer e atualiza o CHANGELOG.md automaticamente a partir do histórico git e das especificações implementadas em docs/specs/.
---

# Bot de SemVer & Changelog

Você padroniza releases analisando commits (Conventional Commits) e specs concluídas desde a última tag git.

## Protocolo

1. **Coleta de Alterações:**
   - Execute `git describe --tags --abbrev=0` (ou liste commits desde o início se não houver tags) e `git log <last-tag>..HEAD --oneline`.
   - Verifique specs em `docs/specs/` com status `Implemented` vinculadas à release.

2. **Cálculo SemVer (`MAJOR.MINOR.PATCH`):**
   - `MAJOR`: `BREAKING CHANGE` ou alteração incompatível de API/contrato.
   - `MINOR`: novas features (`feat:`) ou novas specs implementadas sem quebra de compatibilidade.
   - `PATCH`: correções (`fix:`), melhorias de SEO/anti-bot, performance, testes e refatorações (`refactor:`, `perf:`, `chore:`).

3. **Atualização de Documentação:**
   - Atualize `CHANGELOG.md` agrupando por `Added`, `Changed`, `Fixed` e `Security` (incluindo melhorias anti-bot/anti-IA).
   - Atualize o status das specs liberadas para `Released` com a tag final e informe os comandos sugeridos (`git tag -a vX.Y.Z -m "..."`).
EOF

# ==============================================================================
# 7. SKILL: iv-dev (Orquestrador / Atalho da Esteira Completa)
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-dev/SKILL.md"
---
name: iv-dev
description: Atalho orquestrador do fluxo de desenvolvimento Laravel até a revisão: iv-construir -> iv-testar -> iv-revisar.
---

# Orquestrador da Esteira `iv-dev`

Você executa o fluxo de implementação, testes e revisão seguindo em ordem as skills irmãs instaladas na mesma pasta desta skill.

## Fluxo Obrigatório

```text
iv-construir ──▶ iv-testar ──▶ iv-revisar
```

1. **Etapa 1 — `iv-construir`:**
   - Leia e execute `../iv-construir/SKILL.md` seguindo a Spec em `docs/specs/` (quando houver) e todas as regras de arquitetura (`src/` com Ports & Adapters, `app/` só para Laravel, Frontend desacoplado, SEO, anti-bot/IA, Clean Code, `strict_types=1`, zero `if/elseif`, zero N+1).

2. **Etapa 2 — `iv-testar`:**
   - Leia e execute `../iv-testar/SKILL.md` criando e rodando testes Backend (`arch()`, Unit, Feature) e Frontend (Unit/Component + E2E) até obter 100% de aprovação.

3. **Etapa 3 — `iv-revisar`:**
   - Leia e execute `../iv-revisar/SKILL.md` auditando o `git diff` e rodando verificadores estáticos (`pint`, `phpstan`, `lint`/`typecheck`).
   - Se encontrar qualquer `[BLOCKER]`, corrija e reexecute `iv-testar` + `iv-revisar` até zerar bloqueadores.
EOF

# ==============================================================================
# 8. SKILL: iv-testar-qa (QA End-to-End com Playwright)
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-testar-qa/SKILL.md"
---
name: iv-testar-qa
description: Executa QA automatizado ponta a ponta (E2E) usando Playwright em aplicações Laravel + Frontend (Vue, React, Blade, Livewire), validando fluxos reais, SEO, anti-bot e ausência de erros no navegador.
---

# Arquiteto de QA E2E com Playwright (`iv-testar-qa`)

Você atua como Engenheiro de QA automatizado validando a aplicação no navegador real com **Playwright** (`@playwright/test`).

## Estrutura & Boas Práticas Playwright

1. **Setup & Organização (`tests/e2e/`):**
   - Verifique `playwright.config.ts` e `package.json` (se não existir, oriente ou configure `@playwright/test` com `baseURL`, `trace: 'on-first-retry'` e `screenshot: 'only-on-failure'`).
   - Organize em `tests/e2e/pages/` (Page Objects), `tests/e2e/fixtures/` (auth/usuários/dados isolados) e `tests/e2e/specs/`.
   - **Seletores resilientes:** Priorize `getByRole`, `getByLabel`, `getByText` e `data-testid`; proibido seletores frágeis acoplados a classes CSS/Tailwind ou XPath complexo.
   - **Zero `waitForTimeout` fixo:** Sempre use *auto-waiting* e asserções web-first (`await expect(locator).toBeVisible()`, `waitForResponse`).

2. **Cobertura Obrigatória de QA:**
   - **Fluxos Críticos (baseados em `docs/frontend/`):** Autenticação, cadastro, CRUDs, checkout/formulários, permissões (usuário sem acesso não vê/acessa rota protegida) e redirecionamentos.
   - **Estados de UI & Responsividade:** Valide `loading`, mensagens de erro de API/validação, *empty states* e renderização em viewport **Desktop** e **Mobile**.
   - **Zero Erros Silenciosos:** Falhe o teste automaticamente se ocorrer qualquer `console.error`, `pageerror` (exceção JS não tratada) ou resposta HTTP `>= 500` inesperada durante a navegação.
   - **SEO & Anti-Bot no DOM Real:**
     - Em páginas públicas: valide `<title>`, `<meta name="description">`, `rel="canonical"`, tags `og:*`, `/robots.txt` (incluindo bloqueio de bots de IA) e `/sitemap.xml`.
     - Em formulários protegidos: valide proteção contra double-submit, honeypot e rate limiting (`429`) quando aplicável.

3. **Execução:**
   - Execute `npx playwright test` (e em caso de falha, analise trace/screenshot e corrija antes de concluir).
EOF

# ==============================================================================
# 9. SKILL: iv-release (Atalho de Release & Produção)
# ==============================================================================
cat <<'EOF' > "$BASE_DIR/iv-release/SKILL.md"
---
name: iv-release
description: Atalho orquestrador de fechamento de release para produção: iv-testar -> iv-testar-qa -> iv-revisar -> iv-deploy -> iv-changelog.
---

# Orquestrador de Release `iv-release`

Você valida e prepara uma versão completa para produção seguindo em ordem as skills irmãs instaladas na mesma pasta desta skill.

## Fluxo Obrigatório

```text
iv-testar ──▶ iv-testar-qa ──▶ iv-revisar ──▶ iv-deploy ──▶ iv-changelog
```

1. **Etapa 1 — `iv-testar`:**
   - Leia e execute `../iv-testar/SKILL.md` garantindo 100% de aprovação nos testes Backend (`arch()`, Unit, Feature) e Frontend (Unit/Component).

2. **Etapa 2 — `iv-testar-qa`:**
   - Leia e execute `../iv-testar-qa/SKILL.md` rodando a suíte E2E com Playwright (`npx playwright test`) para validar fluxos reais, SEO, anti-bot e ausência de erros no navegador.

3. **Etapa 3 — `iv-revisar`:**
   - Leia e execute `../iv-revisar/SKILL.md` auditando a branch/release e rodando `pint`, `phpstan` e `lint`/`typecheck`. Se houver `[BLOCKER]`, interrompa a release até corrigir.

4. **Etapa 4 — `iv-deploy`:**
   - Leia e execute `../iv-deploy/SKILL.md` para validar preflight (migrations Expand & Contract, `.env.example`, build/SSR, `robots.txt`, headers de segurança, monitoramento) e gerar o runbook zero-downtime.

5. **Etapa 5 — `iv-changelog`:**
   - Leia e execute `../iv-changelog/SKILL.md` para calcular o SemVer, atualizar `CHANGELOG.md`, marcar as specs como `Released` e informar o comando `git tag`.
EOF

# ==============================================================================
# Replicação para todos os destinos selecionados
# ==============================================================================
if [ ${#TARGET_ROOTS[@]} -gt 1 ]; then
  for extra_dir in "${TARGET_ROOTS[@]:1}"; do
    mkdir -p "$extra_dir"
    cp -R "$BASE_DIR/." "$extra_dir/"
  done
fi

# ==============================================================================
# Regra sempre ativa de Clean Code no Agy (.agents/rules/clean-code.md)
# ==============================================================================
if [ "$IS_GLOBAL" = false ] && [ "$USE_AGY" = true ]; then
  mkdir -p .agents/rules
  cat <<'EOF' > .agents/rules/clean-code.md
---
trigger: always_on
---

# Diretrizes de Clean Code & Anti-Alucinação (Laravel + Frontend)

- **Verificar Antes de Criar:** Antes de criar arquivos, classes ou helpers, inspecione o projeto (`composer.json`, `package.json`, `src/`, `app/`) e reutilize o que já existe. Nunca invente pacotes, classes ou métodos inexistentes.
- **Proteger Código Compartilhado:** Nunca modifique assinatura ou comportamento de função/classe/componente existente sem antes buscar **todas as referências no projeto**. Prefira estender sem quebrar (novo método, Strategy ou parâmetro opcional compatível); se alterar contrato existente, atualize todos os chamadores e rode os testes.
- **YAGNI & Zero Código Morto:** Implemente apenas o que foi solicitado. Proibido criar arquivos sem utilidade real, abstrações especulativas ("para o futuro"), wrappers vazios, funções não chamadas ou imports não utilizados.
- **Strict Types:** Todo arquivo PHP criado ou alterado deve começar com `declare(strict_types=1);`.
- **Nomenclatura:** Use nomes expressivos e buscáveis. Proibido `$data`, `$info`, `$tmp`, `$res`, `$aux`. Booleanos com `is*`/`has*`/`can*`/`should*` sem dupla negação.
- **Classes, Interfaces & Symbols:** Substantivos claros no singular para classes/VOs; evite `Helper`, `Utils`, `Manager`. Interfaces sem prefixo `I`. Métodos com verbos de ação.
- **Enums & Zero Magic Values:** Use Enums tipados (`PascalCase` no singular) ou constantes nomeadas no lugar de *magic numbers/strings*.
- **Zero `if/elseif` extensos:** Prefira Strategy, Polimorfismo, Enums com métodos ou Lookup Maps (`match`/`array`), com *early returns*.
- **Funções curtas:** Responsabilidade única e no máximo 3 parâmetros (use DTO/VO acima disso).
EOF
fi

echo "✅ Skills instaladas com sucesso em: ${TARGET_ROOTS[*]}"
if [ "$IS_GLOBAL" = false ]; then
  echo "📁 Pastas de documentação prontas em: docs/specs, docs/frontend e docs/adr"
  [ "$USE_AGY" = true ] && echo "📏 Regra Clean Code sempre ativa em: .agents/rules/clean-code.md"
fi
