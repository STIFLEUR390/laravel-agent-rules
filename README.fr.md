# Laravel Agent Rules

[English](README.md) | Français

[![Licence : MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)
[![Profils](https://img.shields.io/badge/profils-15-informational)](#matrice)
[![Agents](https://img.shields.io/badge/agents-Claude%20Code%20%7C%20Codex%20%7C%20OpenCode%20%7C%20Pi-black)](#agents-support%C3%A9s)

Profils `AGENTS.md` modulaires et règles associées pour les agents de code qui travaillent sur des applications de style Laravel.

- Laravel PHP 13
- Laravel for Go (bêta)
- Laravel for Rust (bêta)

La bibliothèque couvre cinq formes d'application :

1. Monolithe rendu serveur, sans Inertia.
2. API JSON.
3. Monolithe avec Inertia.
4. Un service dans un système de microservices.
5. Une application qui communique avec d'autres applications.

Compatible avec Claude Code, Codex CLI, OpenCode, Pi et tout outil qui lit `AGENTS.md`.

---

## Démarrage rapide

Clonez la bibliothèque une fois, puis installez un profil dans un projet :

```shell
git clone https://github.com/STIFLEUR390/laravel-agent-rules.git ~/tools/laravel-agent-rules
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/mon-app --profile php/api
```

L'installateur copie la bibliothèque dans `mon-app/agent/`, ajoute un court bloc géré dans `mon-app/AGENTS.md` et crée `CLAUDE.md` avec `@AGENTS.md` si ce fichier est absent.

Depuis le projet :

```shell
cd ~/code/mon-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/inertia
```

Changez de profil plus tard, sans toucher au reste de `AGENTS.md` :

```shell
./agent/bin/install.sh --target . --profile php/monolith
```

Guide complet pour un projet neuf ou existant, avec la configuration de chaque agent :

- [Guide d'utilisation (français)](docs/usage.fr.md)
- [Usage guide (English)](docs/usage.md)

---

## Piles supportées

| Pile | Création | Vérification |
| --- | --- | --- |
| PHP | `laravel new my-app` | `php artisan test`, `./vendor/bin/pint --dirty` |
| Go | `laravel new my-app --go` | `go test ./...`, `gofmt -w .`, `go vet ./...`, `npm run check` |
| Rust | `laravel new my-app --rust` | `cargo test`, `cargo fmt`, `cargo clippy --all-targets`, `npm run check` |

Détails, structure et idioms : `stacks/php-laravel.md`, `stacks/go-laravel.md`, `stacks/rust-laravel.md`.

---

## Agents supportés

| Agent | Point d'entrée | Remarques |
| --- | --- | --- |
| Claude Code | `CLAUDE.md` qui importe `@AGENTS.md` | Sous-agents optionnels dans `.claude/agents/` |
| Codex CLI | `AGENTS.md` depuis la racine du projet | Les fichiers imbriqués sont lus à la demande, limite de 32 Kio |
| OpenCode | `AGENTS.md`, repli sur `CLAUDE.md` | Sous-agents optionnels dans `.opencode/agents/`, commandes dans `.opencode/commands/` |
| Pi | `AGENTS.md` depuis le répertoire de travail vers le haut | Configuration dans `.pi/`, skills dans `.pi/skills/` |

Chaque outil n'a besoin que du point d'entrée. Le profil et les fichiers de règles sont chargés à la demande, le fichier racine reste donc court.

---

## Matrice

| | PHP | Go | Rust |
| --- | --- | --- | --- |
| Monolithe, sans Inertia | `php/monolith/AGENTS.md` | `go/monolith/AGENTS.md` | `rust/monolith/AGENTS.md` |
| API JSON | `php/api/AGENTS.md` | `go/api/AGENTS.md` | `rust/api/AGENTS.md` |
| Inertia | `php/inertia/AGENTS.md` | `go/inertia/AGENTS.md` | `rust/inertia/AGENTS.md` |
| Microservice | `php/microservices/AGENTS.md` | `go/microservices/AGENTS.md` | `rust/microservices/AGENTS.md` |
| Inter-application | `php/interop/AGENTS.md` | `go/interop/AGENTS.md` | `rust/interop/AGENTS.md` |

Routeur : `AGENTS.md` à la racine de ce répertoire.

---

## Pourquoi les fichiers sont séparés

Un `AGENTS.md` unique par profil devient long, répétitif et difficile à maintenir. La bibliothèque sépare :

| Couche | Rôle | Exemple |
| --- | --- | --- |
| Point d'entrée du profil | « Quelles règles s'appliquent ici ? » | `php/api/AGENTS.md` |
| Règles d'architecture | Comportement au niveau de la forme | `rules/patterns/api.md` |
| Référence de pile | Commandes, structure, idioms | `stacks/php-laravel.md` |
| Règles transverses | Sécurité, tests, livraison | `rules/security.md` |

Chaque profil fait environ 80 à 95 lignes. Le contenu détaillé n'est chargé que lorsque la tâche le demande.

---

## Utilisation

### Choisir un profil

| L'application est... | Profil |
| --- | --- |
| Blade ou Livewire, rendu serveur, sans Inertia | `<stack>/monolith` |
| JSON uniquement, consommée par une SPA, un mobile, un CLI ou un service | `<stack>/api` |
| Inertia + React, Vue ou Svelte | `<stack>/inertia` |
| Un service parmi d'autres, propriétaire de ses données | `<stack>/microservices` |
| Appelée par d'autres applications ou recevant des webhooks | `<stack>/interop` |

Un projet peut avoir besoin de deux profils. Chargez les deux et laissez l'audience de la route décider. Ne chargez pas les cinq.

### Modes d'installation

| Mode | Quand l'utiliser |
| --- | --- |
| `copy` (défaut) | Copie autonome et versionnée des règles |
| `clone` | Le projet embarque la bibliothèque sous forme de clone git |
| `link` | Vous modifiez les règles et voulez des changements immédiats, ne pas versionner le lien |

```shell
~/tools/laravel-agent-rules/bin/install.sh -t ~/code/mon-app -p php/api --mode clone
```

### Installation manuelle

```shell
cd ~/code/mon-app
git submodule add https://github.com/STIFLEUR390/laravel-agent-rules.git agent
```

Ajoutez ensuite le point d'entrée dans le `AGENTS.md` racine :

```markdown
Avant toute tâche, lis `agent/php/api/AGENTS.md` et suis son ordre de lecture.
Rapporte les fichiers modifiés, les commandes exécutées, les tests lancés et ce qui n'a pas été vérifié.
```

Pour Claude Code, créez `CLAUDE.md` avec `@AGENTS.md`.

### Mettre à jour les règles

| Mode | Mise à jour |
| --- | --- |
| `copy` | Relancer l'installateur depuis un checkout à jour |
| `clone` | `git -C agent pull --ff-only` |
| sous-module | `git submodule update --remote agent` |
| `link` | `git -C ~/tools/laravel-agent-rules pull --ff-only` |

Ne modifiez pas un répertoire `agent/` installé sur place. Modifiez la bibliothèque amont, ou forkez-la.

### Exemple OpenCode

Sous-agent de projet, `.opencode/agents/laravel-api.md` :

```markdown
---
description: Travail sur une API Laravel PHP avec routes, FormRequests, Resources et tests
mode: subagent
---

Tu travailles sur une API JSON Laravel PHP.

Lis `agent/php/api/AGENTS.md` et suis son ordre de lecture.
Ne modifie pas de fichiers hors du périmètre de la tâche.
Rapporte les fichiers modifiés, les commandes exécutées et ce qui n'a pas été vérifié.
```

Commande de projet, `.opencode/commands/laravel-task.md` :

```markdown
---
description: Implémenter ou relire un changement Laravel avec le profil du projet
agent: build
---

Utilise le profil `agent/php/api/AGENTS.md` et suis son ordre de lecture.

Tâche : $ARGUMENTS

Implémente le plus petit changement correct, ajoute les tests, lance les commandes de vérification,
puis rapporte ce qui a été vérifié et ce qui ne l'a pas été.
```

Le guide contient la configuration équivalente pour Claude Code, Codex CLI et Pi.

---

## Structure du dépôt

```text
agent/                      # installer ce répertoire à la racine d'un projet
  AGENTS.md                 # routeur : sélection du profil et ordre de lecture
  README.md                 # guide en anglais
  README.fr.md              # ce guide
  CLAUDE.md                 # notes de maintenance du dépôt
  LICENSE
  bin/
    install.sh              # installer ou mettre à jour les règles dans un projet
    check.sh                # valider la matrice, les titres et les chemins
  docs/
    usage.md                # guide d'installation et par agent
    usage.fr.md             # version française
  rules/
    core.md                 # accord de travail, discipline de changement, DoD
    security.md             # authn/authz, entrées, secrets, webhooks, multi-tenant
    testing.md              # stratégie de tests, fakes, matrices, contrats
    delivery.md             # build, déploiement, migrations, observabilité
    patterns/
      monolith.md
      api.md
      inertia.md
      microservices.md
      interop.md
  stacks/
    php-laravel.md
    go-laravel.md
    rust-laravel.md
  php/
    monolith/AGENTS.md
    api/AGENTS.md
    inertia/AGENTS.md
    microservices/AGENTS.md
    interop/AGENTS.md
  go/ ...                   # les cinq mêmes profils
  rust/ ...                 # les cinq mêmes profils
```

---

## Règles de conception

- Le comportement indépendant de la pile va dans `rules/`.
- Le comportement d'architecture va dans `rules/patterns/`.
- La syntaxe, les commandes et la structure vont dans `stacks/`.
- Les profils se contentent de sélectionner et résumer.
- Chaque règle doit être applicable et testable.
- Préférez MUST et MUST NOT aux conseils vagues.
- Ne dupliquez pas une règle à trois endroits. Liez-la.
- La sécurité, la propriété des données et la vérification ne sont pas négociables.

---

## Maintenance

Quand la documentation du framework change :

1. Mettez à jour les `stacks/*.md` concernés en premier. Les commandes et API changent le plus souvent.
2. Mettez à jour le fichier de pattern si la règle d'architecture a changé.
3. Mettez à jour le profil `AGENTS.md` seulement si le résumé ou l'ordre de lecture a changé.
4. Vérifiez chaque lien relatif après un déplacement de fichier.
5. Gardez la matrice du `AGENTS.md` racine synchronisée.

Pour ajouter un pattern :

1. Ajoutez `rules/patterns/<nom>.md`.
2. Ajoutez un profil par pile sous `<stack>/<nom>/AGENTS.md`.
3. Ajoutez la ligne dans la matrice racine et dans ce README.
4. Ajoutez la route dans la table de sélection de `AGENTS.md`.

Pour ajouter une pile :

1. Ajoutez `stacks/<stack>.md` avec création, vérification, build, structure, idioms, pièges et docs sources.
2. Ajoutez cinq profils sous `<stack>/`.
3. Mettez à jour les deux matrices.

Validez avant de committer :

```shell
./bin/check.sh
```

---

## Liste de vérification de ces fichiers

- [ ] Chaque profil pointe vers des fichiers existants.
- [ ] Chaque profil indique quand l'utiliser et quand ne pas l'utiliser.
- [ ] Chaque profil contient une carte du projet, des règles must/must-not, un workflow, une vérification, un handoff et des références.
- [ ] Chaque document de pile contient les bonnes commandes de création, développement, test, formatage et build.
- [ ] Chaque document de pattern couvre le chemin nominal, les erreurs, la sécurité, les tests et les anti-patterns.
- [ ] Aucun profil ne contient le jeu de règles complet d'un autre profil.
- [ ] Le routeur racine couvre les combinaisons, pas seulement les profils isolés.
- [ ] Le README explique l'utilisation avec AGENTS.md, les agents OpenCode et les commandes OpenCode.
- [ ] L'installateur est idempotent et préserve le contenu existant de `AGENTS.md`.
- [ ] `bin/check.sh` passe.
- [ ] Pas de tirets cadratins ni de texte décoratif qui gêne le copier-coller.

---

## Documentation amont utilisée

Les règles ont été distillées depuis la documentation officielle de Laravel. Ces documents sources ne sont pas inclus dans ce dépôt :

- Laravel PHP 13 : installation, structure, routing, contrôleurs, validation, Eloquent, migrations, authentification, autorisation, queues, événements, client HTTP, tests, déploiement.
- Laravel for Go : mêmes sujets, plus Inertia.
- Laravel for Rust : mêmes sujets, plus Inertia.
- Inertia v3 pour Laravel : protocole, pages, props, formulaires, rechargements partiels et comportement avancé.

Table des sources :

| Sujet | PHP | Go | Rust |
| --- | --- | --- | --- |
| Installation | `laravel/installation.md` | `go/installation.md` | `rust/installation.md` |
| Structure | `laravel/structure.md` | `go/structure.md` | `rust/structure.md` |
| Routing | `laravel/routing.md` | `go/routing.md` | `rust/routing.md` |
| Handlers/contrôleurs | `laravel/controllers.md` | `go/handlers.md` | `rust/handlers.md` |
| Validation | `laravel/validation.md` | `go/validation.md` | `rust/validation.md` |
| Modèles | `laravel/eloquent.md` | `go/models.md` | `rust/models.md` |
| Migrations | `laravel/migrations.md` | `go/migrations.md` | `rust/migrations.md` |
| Auth | `laravel/authentication.md` | `go/authentication.md` | `rust/authentication.md` |
| Autorisation | `laravel/authorization.md` | `go/authorization.md` | `rust/authorization.md` |
| Queues | `laravel/queues.md` | `go/queues.md` | `rust/queues.md` |
| Événements | `laravel/events.md` | `go/events.md` | `rust/events.md` |
| Client HTTP | `laravel/http-client.md` | `go/http-client.md` | `rust/http-client.md` |
| Tests | `laravel/testing.md` | `go/testing.md` | `rust/testing.md` |
| Déploiement | `laravel/deployment.md` | `go/deployment.md` | `rust/deployment.md` |
| Inertia | `inertia-js/laravel-inertia/` | `go/inertia.md` | `rust/inertia.md` |

Pour Inertia, le protocole partagé et le comportement client se trouvent dans :

- `inertia-js/laravel-inertia/core-concepts/`
- `inertia-js/laravel-inertia/the-basics/`
- `inertia-js/laravel-inertia/data-props/`
- `inertia-js/laravel-inertia/advanced/`

---

## Licence

MIT. Voir [LICENSE](LICENSE).
