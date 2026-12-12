# Microcks Agentic Workflow

Un dépôt de contrats d'API de démonstration qui s'améliore seul, grâce à la boîte à outils
[microcks-agentic-toolkit](https://github.com/SebastienDegodez/microcks-agentic-toolkit). Chaque API de `apis/` a son
contrat OpenAPI et ses exemples [Microcks](https://microcks.io) (APIExamples) ; la boîte à outils propose de meilleurs
exemples, toujours par une pull request relue, et Microcks juge tout ce qui entre.

## Ce qui tourne ici

| Workflow | Quand | Ce qu'il fait |
| --- | --- | --- |
| [Deterministic examples](.github/workflows/level-1.yml) | push sur `apis/` ou `.foundry/`, à la main, chaque lundi | Propositions déterministes d'API Foundry, lint puis Microcks, une PR brouillon par API |
| [Checks](.github/workflows/checks.yml) | chaque PR qui touche `apis/` ou `.foundry/` | Lint puis Microcks |
| [AI examples](.github/workflows/improve-examples.md) | après « Deterministic examples » réussi si le secret `COPILOT_GITHUB_TOKEN` existe, ou à la main | L'agent du niveau 2 (gh-aw), hérité de la boîte à outils |

Les trois appellent la boîte à outils à un commit épinglé (SHA complet). Le pas-à-pas, les réglages et les secrets :
[docs/brancher.md](https://github.com/SebastienDegodez/microcks-agentic-toolkit/blob/main/docs/brancher.md) de la
boîte à outils.

## API de départ

| API | Origine | État de départ |
| --- | --- | --- |
| `pastry` | [exemple API Pastry de Microcks](https://github.com/microcks/microcks/blob/master/samples/APIPastry-openapi.yaml) (MIT) | exemples dans le contrat |
| `customer-accounts` | démo assurance | exemples écrits à la main |
| `claims-and-contracts` | démo assurance | contrat seul |

`.foundry/config.yaml` donne la graine du niveau 1 : même contrat et même graine donnent les mêmes propositions.
