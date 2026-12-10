# Microcks Agentic Workflow

Un dépôt de contrats d'API qui s'améliore seul. Chaque API de `apis/` a son contrat OpenAPI et ses exemples
[Microcks](https://microcks.io) (APIExamples). Deux niveaux proposent de meilleurs jeux de données, toujours par une
pull request relue, et Microcks juge tout ce qui entre.

```mermaid
flowchart LR
  repo[apis/<br/>OpenAPI + APIExamples] --> l1[Niveau 1<br/>déterministe]
  l1 --> l2[Niveau 2<br/>agent]
  l2 --> checks[Lint puis Microcks]
  l1 --> checks
  checks --> pr[PR relue<br/>une par API]
  pr -->|fusion| repo
```

Chaque proposition passe les contrôles **avant** sa PR, dans cet ordre, et chaque PR les rejoue :

```
Niveau 1 ou agent ──► branche par API ──► Lint ──► Microcks ──► PR brouillon
                                           │          │
                                       échec : pas    rejet : PR niveau 1 « needs-values »,
                                       de PR          pas de PR pour l'agent
```

- **Niveau 1** : la commande `foundry generate` d'[API Foundry](https://github.com/sebastiendegodez/api-foundry), à un
  commit épinglé, propose des exemples reproductibles (`apis/<api>/foundry.examples.yaml`) et un manifeste des trous
  (`no-example`, `no-error-response`, `placeholder-values`). Il n'invente aucune valeur qu'il ne sait pas résoudre.
- **Niveau 2** : un agent lit le manifeste et rend les exemples cohérents entre opérations, relie chaque erreur à la
  requête qui la provoque, remplace les valeurs génériques (`apis/<api>/ai.examples.yaml`). Ses
  [règles](prompts/improve-examples-rules.md) sont les mêmes en CI et en local.
- **Lint** : Spectral avec le [ruleset Microcks](https://github.com/microcks/microcks-spectral-ruleset) sur chaque
  contrat, schéma Microcks sur chaque fichier d'exemples. Les erreurs bloquent, les avertissements informent.
- **Microcks** : importe l'API dans un Microcks éphémère et teste le mock contre le contrat.

## Brancher dans un dépôt de contrats

| | GitHub (github.com, GHE.com) | Azure DevOps | En local |
| --- | --- | --- | --- |
| Contrôles d'une PR (lint puis Microcks) | workflow réutilisable | template | script |
| Niveau 1 | workflow réutilisable | template | script |
| Niveau 2 | agent gh-aw hérité | non | skill (Claude Code, Copilot CLI) |

Le pas-à-pas, les réglages et les secrets de chaque cas : **[docs/brancher.md](docs/brancher.md)**.

## API de départ

| API | Origine | État de départ |
| --- | --- | --- |
| `pastry` | [exemple API Pastry de Microcks](https://github.com/microcks/microcks/blob/master/samples/APIPastry-openapi.yaml) (MIT) | exemples dans le contrat |
| `customer-accounts` | démo assurance | exemples écrits à la main |
| `claims-and-contracts` | démo assurance | contrat seul |

## Lancer les tests

```bash
npm ci
FOUNDRY_BIN=/chemin/vers/foundry GH_AW_BIN=gh-aw npx cucumber-js
```

Les scénarios sont dans [features/](features/). Ceux marqués `@microcks` lancent un Microcks avec Docker.
