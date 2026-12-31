# Beyond Diary documentation package

Author: Tanmay Jadhav

Status: deepened implementation baseline, 30 December 2026. TBD items remain explicit and must not be invented in code.

Official product name: **Beyond Diary**

Mobile: Flutter for Android and iOS  
Backend: NestJS API + worker  
Search: PostgreSQL + pgvector + Cohere embed-v4.0  
Files: Cloudflare R2 private buckets and signed URLs

Quality bar: production, not localhost. MVP follows the screen boards, not the LifeStory prototype.

## How to read this package

1. Decision log and requirements
2. Design contracts: HLD, workflows, schema, API, LLD
3. AI, security, engineering
4. Testing and operations before release

Root AI instructions: [`../AGENTS.md`](../AGENTS.md)

## Documents and code are separate

All documents live in `docs/`. Code lives in `apps/`.

- [Project management: plan, tracker, backlog, setup](08-project-management/)
- [Source materials: synopsis, paper, presentation, screen boards](09-source-materials/)

## Hard product rules

- Preview before save is mandatory
- `raw_text` is immutable
- Every private query is owner-scoped
- Biography reading is free; local PDF/print is Premium
- Settings data export is free
- Secrets never ship in Flutter

## Index

### Inception
- [01 Consolidated understanding](00-inception/01-consolidated-project-understanding.md)
- [02 Documentation roadmap](00-inception/02-documentation-roadmap.md)
- [03 Decision log](00-inception/03-open-decisions.md)

### Requirements
- [01 PRD](01-requirements/01-prd.md)
- [02 SRS](01-requirements/02-srs.md)
- [03 User stories](01-requirements/03-user-stories-and-acceptance-criteria.md)
- [04 Feature breakdown](01-requirements/04-feature-breakdown-structure.md)

### Design
- [05 HLD](02-design/05-hld.md)
- [06 LLD](02-design/06-lld.md)
- [07 Database schema](02-design/07-database-schema.md)
- [08 API](02-design/08-api-documentation.md)
- [09 Workflows](02-design/09-workflows-and-interactions.md)

### AI
- [10 AI processing](03-ai/10-ai-integration-and-processing.md)
- [11 Semantic search](03-ai/11-semantic-search-and-memory-retrieval.md)
- [12 Content generation](03-ai/12-intelligent-content-generation.md)

### Engineering
- [13 Developer handbook](04-engineering/13-developer-handbook.md)
- [14 Folder structure](04-engineering/14-repository-and-folder-structure.md)
- [15 Coding standards](04-engineering/15-coding-standards.md)
- [16 Environment](04-engineering/16-environment-configuration.md)
- [17 Git](04-engineering/17-git-and-collaboration.md)
- [18 AI-assisted development](04-engineering/18-ai-assisted-development.md)

### Security
- [19 Security design](05-security/19-security-design.md)
- [20 Privacy](05-security/20-privacy-and-retention.md)
- [21 Threat model](05-security/21-threat-model.md)
- [22 AI safety](05-security/22-ai-safety-and-validation.md)

### Testing
- [23 Strategy](06-testing/23-testing-strategy.md)
- [24 Test cases](06-testing/24-test-cases.md)
- [25 API testing](06-testing/25-api-testing.md)
- [26 Integration testing](06-testing/26-integration-testing.md)
- [27 Bug tracking](06-testing/27-bug-tracking.md)
- [28 UAT](06-testing/28-uat.md)

### Operations
- [29 Deployment](07-operations/29-deployment-guide.md)
- [30 Backup](07-operations/30-backup-and-recovery.md)
- [31 Monitoring](07-operations/31-monitoring-and-logging.md)
- [32 User manual](07-operations/32-user-manual.md)
- [33 Maintenance](07-operations/33-maintenance-and-future-enhancements.md)
