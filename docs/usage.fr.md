# Utiliser les règles dans un projet Laravel

Cette bibliothèque n'exécute aucun code. Elle donne à un agent de code un point d'entrée unique (`AGENTS.md`) qui sélectionne un profil d'architecture, et ce profil indique les règles à lire.

Ce guide branche la bibliothèque dans un projet Laravel neuf ou existant, puis dans les agents qui lisent `AGENTS.md` : Claude Code, Codex CLI, OpenCode et Pi.

---

## 1. Ce que l'installation produit

```text
mon-app/
  AGENTS.md              # bloc géré, pointe vers un seul profil
  CLAUDE.md              # @AGENTS.md, créé seulement s'il est absent
  agent/
    AGENTS.md            # routeur de la bibliothèque
    php|go|rust/...      # les 15 profils
    rules/               # règles transverses et par architecture
    stacks/              # commandes et structure par langage
    bin/install.sh       # relancer dans le projet pour changer de profil
    bin/check.sh         # valide la bibliothèque
```

L'agent lit d'abord le `AGENTS.md` à la racine. Ce fichier l'envoie vers un profil, le profil l'envoie vers les fichiers de règles, et seuls ces fichiers sont chargés. Le reste n'entre pas dans le contexte tant que la tâche ne le demande pas.

```text
mon-app/AGENTS.md
  -> agent/<stack>/<pattern>/AGENTS.md
       -> agent/rules/core.md
       -> agent/rules/patterns/<pattern>.md
       -> agent/stacks/<stack>-laravel.md
       -> agent/rules/security.md, testing.md, delivery.md (si pertinent)
```

---

## 2. Choisir le profil

| L'application est... | Profil |
| --- | --- |
| Blade ou Livewire, rendu serveur, sans Inertia | `<stack>/monolith` |
| JSON uniquement, consommée par une SPA, un mobile, un CLI ou un service | `<stack>/api` |
| Inertia + React, Vue ou Svelte | `<stack>/inertia` |
| Un service parmi d'autres, propriétaire de ses données | `<stack>/microservices` |
| Appelée par d'autres applications ou recevant des webhooks | `<stack>/interop` |

`<stack>` vaut `php`, `go` ou `rust`.

Détecter la forme d'une application PHP existante :

```shell
grep -E '"(inertiajs/inertia-laravel|laravel/sanctum|livewire/livewire)"' composer.json
ls routes/web.php routes/api.php resources/views resources/js 2>/dev/null
```

- `inertiajs/inertia-laravel` avec `resources/js/app.*` indique `inertia`.
- `routes/api.php` avec des clients machine indique `api`.
- Des pages Blade ou Livewire indiquent `monolith`.
- Plusieurs déployables avec leurs propres bases indiquent `microservices`.

Un projet peut avoir besoin de deux profils. Chargez les deux et laissez l'audience de la route décider : les routes navigateur utilisent monolith ou Inertia, les routes machine utilisent API, les webhooks entrants utilisent interop.

Ne chargez pas les cinq profils. Cela ajoute du bruit et des consignes contradictoires.

---

## 3. Installation

### Prérequis

- bash 4 ou plus, `cp`, `git`, `awk`
- Linux, macOS ou WSL sous Windows
- Un répertoire de projet Laravel, Laravel for Go ou Laravel for Rust

### Voie rapide

Clonez la bibliothèque une fois, puis installez un profil dans un projet :

```shell
git clone https://github.com/STIFLEUR390/laravel-agent-rules.git ~/tools/laravel-agent-rules
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/mon-app --profile php/api
```

Depuis le projet :

```shell
cd ~/code/mon-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/api
```

L'installateur :

1. copie la bibliothèque dans `mon-app/agent/`,
2. crée `mon-app/AGENTS.md`, ou ajoute un bloc géré si le fichier existe déjà,
3. crée `mon-app/CLAUDE.md` contenant `@AGENTS.md` si ce fichier n'existe pas.

Tout ce qui se trouve entre les marqueurs `laravel-agent-rules:start` et `laravel-agent-rules:end` appartient à l'installateur. Vos notes au-dessus et en dessous du bloc sont conservées.

### Modes

| Mode | Commande | Quand l'utiliser |
| --- | --- | --- |
| `copy` | `--mode copy` (défaut) | Copie autonome et versionnée avec le projet |
| `clone` | `--mode clone` | Le projet embarque la bibliothèque sous forme de clone git |
| `link` | `--mode link` | Vous modifiez les règles et voulez des changements immédiats, ne pas versionner le lien |

Mode clone :

```shell
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/mon-app --profile php/api --mode clone
```

Mode link :

```shell
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/mon-app --profile php/api --mode link
```

### Sans l'installateur

Sous-module git :

```shell
cd ~/code/mon-app
git submodule add https://github.com/STIFLEUR390/laravel-agent-rules.git agent
```

Clone simple :

```shell
cd ~/code/mon-app
git clone --depth 1 https://github.com/STIFLEUR390/laravel-agent-rules.git agent
```

Ajoutez ensuite le point d'entrée dans le `AGENTS.md` racine :

```markdown
Avant toute tâche, lis `agent/php/api/AGENTS.md` et suis son ordre de lecture.
Rapporte les fichiers modifiés, les commandes exécutées, les tests lancés et ce qui n'a pas été vérifié.
```

Et pour Claude Code, créez `CLAUDE.md` avec :

```markdown
@AGENTS.md
```

### Changer de profil plus tard

Depuis le projet :

```shell
./agent/bin/install.sh --target . --profile php/inertia
```

La commande réécrit le bloc géré et laisse le reste de `AGENTS.md` intact.

### Mettre à jour les règles

| Mode | Mise à jour |
| --- | --- |
| `copy` | Relancer l'installateur depuis un checkout à jour, avec le même profil |
| `clone` | `git -C agent pull --ff-only` |
| sous-module | `git submodule update --remote agent` |
| `link` | `git -C ~/tools/laravel-agent-rules pull --ff-only` |

Ne modifiez pas les fichiers dans un répertoire `agent/` installé. Modifiez la bibliothèque amont, ou forkez-la.

---

## 4. Nouveau projet Laravel

### PHP

```shell
laravel new mon-app
cd mon-app
```

Choisissez le starter kit qui correspond au profil :

| Starter kit | Profil |
| --- | --- |
| React, Vue ou Svelte | `php/inertia` |
| Livewire | `php/monolith` |
| Aucun | `php/api` ou `php/monolith` |

Puis installez et commitez :

```shell
~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/inertia
git add agent AGENTS.md CLAUDE.md
git commit -m "chore: add Laravel agent rules"
```

### Laravel for Go

```shell
laravel new mon-app --go
cd mon-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile go/inertia
```

### Laravel for Rust

```shell
laravel new mon-app --rust
cd mon-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile rust/inertia
```

### Premier prompt

Ouvrez l'agent dans le répertoire du projet et envoyez :

```text
Lis agent/php/inertia/AGENTS.md et suis son ordre de lecture.
Avant de modifier du code, liste le profil et les fichiers de règles chargés, ainsi que les commandes de vérification que tu vas lancer.
```

La réponse doit nommer le profil, `rules/core.md`, le fichier de pattern et le fichier de stack. Sinon, voir la section 8.

---

## 5. Projet Laravel existant

1. Détectez la forme avec les commandes de la section 2.
2. Vérifiez ce qui existe déjà :

   ```shell
   ls AGENTS.md CLAUDE.md .cursor/rules .claude .opencode .pi 2>/dev/null
   ```

3. Installez :

   ```shell
   ~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/api
   ```

4. Lisez le `AGENTS.md` racine obtenu. L'installateur ajoute son bloc après le contenu existant et le préserve.
5. Commitez les règles séparément de votre travail fonctionnel :

   ```shell
   git add agent AGENTS.md CLAUDE.md
   git commit -m "chore: add Laravel agent rules"
   ```

Remarques pour un dépôt existant :

- Si `CLAUDE.md` existe déjà, l'installateur ne le modifie pas. Ajoutez `@AGENTS.md` en haut pour que Claude Code importe les instructions racine.
- Si un autre outil utilise déjà `AGENTS.md`, gardez les deux ensembles de consignes. Le bloc géré est court et se place après votre contenu.
- Si le projet contient des répertoires générés ou vendor, les règles demandent déjà à l'agent de rester dans le périmètre. Ajoutez une note dans votre propre contenu si le projet a d'autres chemins protégés.

---

## 6. Configuration par agent

### Claude Code

Claude Code lit `CLAUDE.md`. L'installateur crée ce pont quand le fichier est absent :

```markdown
@AGENTS.md
```

Claude Code lit aussi `~/.claude/CLAUDE.md` pour les instructions utilisateur. Gardez les règles d'architecture du projet dans le projet, pas dans le fichier global.

Un sous-agent de projet garde le travail API dans un contexte plus serré. Créez `.claude/agents/laravel-api.md` :

```markdown
---
name: laravel-api
description: Travail sur une API Laravel PHP : routes, FormRequests, API Resources, Sanctum et tests Pest. À utiliser pour les endpoints JSON et les contrats.
tools: Read, Grep, Glob, Edit, Bash
model: inherit
---

Lis `agent/php/api/AGENTS.md` d'abord et suis son ordre de lecture.
Ne modifie pas de fichiers hors de l'endpoint demandé, de ses tests et des routes nécessaires.
Rapporte les fichiers modifiés, les commandes exécutées et ce qui n'a pas été vérifié.
```

Gérez les sous-agents avec `/agents`, ou demandez-le directement :

```text
Utilise le sous-agent laravel-api pour ajouter l'endpoint d'index des factures.
```

Si votre version de Claude Code lit directement `AGENTS.md`, le pont `CLAUDE.md` reste sans effet de bord.

### Codex CLI

Codex construit une chaîne d'instructions au démarrage :

1. `~/.codex/AGENTS.override.md`, ou `~/.codex/AGENTS.md` si aucun override n'existe,
2. `AGENTS.override.md` ou `AGENTS.md` depuis la racine du projet jusqu'au répertoire courant.

Le `AGENTS.md` racine créé par l'installateur suffit. Les fichiers imbriqués comme `agent/php/api/AGENTS.md` ne sont pas chargés automatiquement, volontairement : le profil est lu quand le fichier racine demande à l'agent de le lire.

Codex limite la taille cumulée des fichiers d'instructions à 32 Kio (`project_doc_max_bytes`). Le fichier racine fait quelques centaines d'octets, la limite ne pose donc problème que si vous ajoutez beaucoup de contenu personnel.

```shell
cd ~/code/mon-app
codex
# ou en non interactif
codex exec "Lis agent/php/api/AGENTS.md, puis liste les règles que tu vas suivre pour cette tâche."
# ou une revue
codex review
```

Utilisez `~/.codex/AGENTS.md` pour les préférences globales de la machine et gardez les règles d'architecture du projet dans le fichier du projet.

### OpenCode

OpenCode lit `AGENTS.md` dans le répertoire de configuration global et dans le projet. Dans un répertoire sans `AGENTS.md`, il se rabat sur `CLAUDE.md`. Ne maintenez pas les deux : le `AGENTS.md` du projet gagne.

Sous-agent de projet, `.opencode/agents/laravel-api.md` :

```markdown
---
description: Travail sur une API Laravel PHP avec routes, FormRequests, Resources et tests
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: allow
  - action: shell
    resource: "php artisan test*"
    effect: allow
  - action: shell
    resource: "composer *"
    effect: ask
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

Implémente le plus petit changement correct, ajoute ou mets à jour les tests, lance les commandes
de vérification, puis rapporte ce qui a été vérifié et ce qui ne l'a pas été.
```

Lancez-la avec `/laravel-task ajouter la pagination à l'endpoint des factures`.

Pour ajouter des fichiers d'instructions supplémentaires, utilisez le tableau `instructions` dans `opencode.json` ou `opencode.jsonc` :

```json
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": ["agent/rules/core.md"]
}
```

Préférez le point d'entrée du profil. Lister directement les fichiers de règles contourne la logique de sélection du profil.

### Pi

Pi (pi.dev) charge les fichiers de contexte nommés `AGENTS.md` ou `CLAUDE.md` depuis le répertoire de travail et ses parents, ainsi que depuis le répertoire de l'agent (`~/.pi/agent/AGENTS.md`). Aucun fichier de projet supplémentaire n'est nécessaire.

```shell
cd ~/code/mon-app
pi
# ou en une seule fois
pi -p "Lis agent/php/monolith/AGENTS.md et résume les règles avant toute modification."
```

Pi accepte aussi une configuration de projet dans `.pi/` et des skills réutilisables dans `.pi/skills/`. Utilisez un skill quand le même processus se répète, par exemple une checklist de release. Gardez les règles d'architecture dans `agent/`, ne les copiez pas dans un skill.

Ne lancez pas Pi avec `--no-context-files` sauf si vous voulez volontairement ignorer `AGENTS.md`.

---

## 7. Prompts types

Prompt de vérification, à lancer une fois après l'installation :

```text
Liste les fichiers d'instructions chargés pour cette session et l'ordre de lecture que tu vas suivre.
Ne modifie aucun fichier pour l'instant.
```

Prompt de fonctionnalité :

```text
Implémente <fonctionnalité> dans cette application Laravel.
Suis agent/php/api/AGENTS.md et les règles qu'il référence.
Ajoute ou mets à jour les tests du changement.
Lance les commandes de vérification du profil.
Rapporte les fichiers modifiés, les commandes exécutées, les résultats des tests et ce qui n'a pas été vérifié.
```

Prompt de revue :

```text
Relis le diff courant par rapport à agent/php/api/AGENTS.md et aux règles qu'il référence.
Classe les constats par sévérité avec le fichier et la ligne.
Ne modifie aucun fichier.
```

---

## 8. Dépannage

| Symptôme | Cause probable | Correctif |
| --- | --- | --- |
| L'agent ne trouve pas le profil | Un seul fichier de profil a été copié | Réinstallez l'arborescence `agent/` complète |
| Claude Code ignore tout | Pas de `CLAUDE.md`, ou il n'importe pas le fichier racine | Ajoutez `@AGENTS.md` dans `CLAUDE.md` |
| Codex ignore les règles | Codex a été lancé hors de la racine du projet | Lancez-le dans le projet, ou ajoutez `AGENTS.md` au parent qui porte le dépôt |
| Codex tronque les instructions | Les fichiers cumulés dépassent 32 Kio | Allégez vos instructions racine ou augmentez `project_doc_max_bytes` |
| OpenCode charge le mauvais fichier | Un `CLAUDE.md` existe sans `AGENTS.md` | Ajoutez le `AGENTS.md` du projet, il est prioritaire |
| Pi ignore les règles | `--no-context-files` est actif | Retirez l'option |
| Les règles se contredisent | Deux profils ont été collés dans le même fichier | Gardez un seul point d'entrée, ou séparez les points d'entrée par répertoire |
| Les liens relatifs cassent | Un profil a été copié seul | Conservez la structure de la bibliothèque |

Monorepo : placez un `AGENTS.md` à la racine de chaque application et installez le profil correspondant à cet endroit. Ne mettez pas un profil unique à la racine du monorepo en espérant qu'il convienne à toutes les applications.

---

## 9. Intégration continue

La bibliothèque fournit son propre validateur. Lancez-le après une mise à jour des règles :

```shell
./agent/bin/check.sh
```

Exemple GitHub Actions :

```yaml
name: agent-rules

on:
  push:
  pull_request:

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - run: ./agent/bin/check.sh
```

---

## 10. À éviter

- Ne chargez pas tous les profils. Un profil par application, plus un second seulement pour une seconde audience.
- Ne collez pas le texte des règles dans `AGENTS.md`. Gardez le point d'entrée court et laissez l'agent lire les fichiers référencés.
- Ne modifiez pas une copie installée sur place. Corrigez la bibliothèque amont ou forkez-la.
- Ne commitez pas un lien symbolique du mode `link` dans un dépôt partagé.
- Ne traitez pas ces fichiers comme un remplacement de la documentation du framework. Ils indiquent les docs exactes à lire.
