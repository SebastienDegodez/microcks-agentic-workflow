# Microcks Agentic Workflow

Un dépôt de contrats d'API qui s'améliore seul. Chaque API de `apis/` a son contrat OpenAPI et ses exemples
[Microcks](https://microcks.io) (APIExamples). Deux niveaux proposent de meilleurs jeux de données, toujours par une
pull request relue, et Microcks juge tout ce qui entre.

```mermaid
flowchart LR
  repo[apis/<br/>OpenAPI + APIExamples] --> l1[Niveau 1<br/>Action déterministe]
  l1 --> l2[Niveau 2<br/>agent gh-aw]
  l2 --> judge[Microcks<br/>import + test]
  judge --> pr[PR relue<br/>une par API]
  pr -->|fusion| repo
```

- **Niveau 1** ([action](.github/actions/level-1/action.yml)) : la commande `foundry generate`
  d'[API Foundry](https://github.com/sebastiendegodez/api-foundry), à un commit épinglé, propose des exemples
  reproductibles et écrit un manifeste : opérations, exemples existants, trous (`no-example`, `no-error-response`,
  `placeholder-values`). Sur la branche principale (push, à la main ou chaque lundi), il ouvre une PR brouillon par
  API dont la proposition change le dépôt, dans `apis/<api>/foundry.examples.yaml`. Le verdict de Microcks est dans la
  description : le niveau 1 n'invente aucune valeur qu'il ne sait pas résoudre, donc une PR rejetée porte le label
  `needs-values`, à compléter par une personne, un dictionnaire d'équipe ou l'agent.
- **Niveau 2** ([agent commun](.github/workflows/shared/microcks-agent.md)) : un GitHub Agentic Workflow lit le
  manifeste et rend les exemples cohérents entre opérations, relie chaque erreur à la requête qui la provoque, remplace
  les valeurs génériques. Il écrit `apis/<api>/ai.examples.yaml` et ouvre une PR brouillon par API.
- **Juge** ([script](scripts/microcks-check.sh)) : importe chaque API dans un Microcks éphémère et teste le mock
  contre le contrat. Un exemple qui contredit son contrat bloque la PR de l'agent avant même qu'elle existe.

## Hériter de l'agent, sur github.com ou GHE.com

Un dépôt copie un seul fichier dans `.github/workflows/`, puis lance `gh aw compile` :

| Hôte | Fichier | Différence |
| --- | --- | --- |
| github.com | [improve-examples.md](examples/consumer/github.com/improve-examples.md) | aucune |
| GHE.com | [improve-examples.md](examples/consumer/ghe.com/improve-examples.md) | `engine.api-target: copilot-api.<tenant>.ghe.com` |

L'import distant est résolu et mis en cache à la compilation : le dépôt GHE.com n'a pas besoin d'atteindre github.com
pour compiler une seconde fois. Le moteur est Copilot ; il lui faut le secret `COPILOT_GITHUB_TOKEN`.

## API de départ

| API | Origine | État de départ |
| --- | --- | --- |
| `pastry` | [exemple API Pastry de Microcks](https://github.com/microcks/microcks/blob/master/samples/APIPastry-openapi.yaml) (MIT) | exemples dans le contrat |
| `customer-accounts` | démo assurance | exemples écrits à la main |
| `claims-and-contracts` | démo assurance | contrat seul |

Pour que les workflows puissent ouvrir des PR, cocher « Allow GitHub Actions to create and approve pull requests »
dans Settings → Actions → General.

## Lancer les tests

```bash
npm ci
FOUNDRY_BIN=/chemin/vers/foundry GH_AW_BIN=gh-aw npx cucumber-js
```

Les scénarios sont dans [features/](features/). Ceux marqués `@microcks` lancent un Microcks avec Docker.
