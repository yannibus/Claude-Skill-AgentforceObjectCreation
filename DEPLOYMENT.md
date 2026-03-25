# Déploiement vers GitHub

Guide rapide pour pousser cette skill vers le repo GitHub.

---

## 📋 Prérequis

```bash
# Vérifier que Git est configuré
git config --global user.name
git config --global user.email

# Vérifier l'authentification GitHub
gh auth status
# OU si vous n'avez pas gh CLI:
# Vérifier que vous avez une clé SSH ou un token GitHub
```

---

## 🚀 Déploiement Initial

### Étape 1: Vérifier le remote

```bash
cd /tmp/claude-skill-package
git remote -v
```

Devrait afficher:
```
origin  https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git (fetch)
origin  https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git (push)
```

### Étape 2: Pousser vers GitHub

```bash
cd /tmp/claude-skill-package
git push -u origin main
```

**Note:** Si le repo existe déjà sur GitHub avec du contenu, utilisez `--force` (⚠️ attention, écrase l'historique):

```bash
git push -u origin main --force
```

### Étape 3: Vérifier sur GitHub

Ouvrir: https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation

Vous devriez voir:
- ✅ README.md affiché sur la page d'accueil
- ✅ 14 fichiers + 2 dossiers (templates/, references/)
- ✅ 2 commits dans l'historique

---

## 📁 Structure du Repo

```
Claude-Skill-AgentforceObjectCreation/
├── README.md                # Landing page GitHub
├── INSTALLATION.md          # Guide d'installation complet
├── QUICKSTART.md            # Tutorial 5 minutes
├── EXAMPLES.md              # Exemples par industrie
├── SKILL.md                # Doc technique complète
├── CHECKLIST.md            # Phase 0 discovery checklist
├── DEPLOYMENT.md           # Ce fichier (instructions de déploiement)
├── generator.py            # Script Python helper
├── LICENSE                 # MIT License
├── .gitignore             # Exclusions Git
├── templates/             # Templates Apex/Flow/PromptTemplate
│   ├── README.md
│   ├── MeetingNotesParser.cls
│   ├── MeetingNotesParserTest.cls
│   ├── MeetingNotes_Analyzer.genAiPromptTemplate-meta.xml
│   └── MeetingNotes_Processor.flow-meta.xml
└── references/            # Documentation de référence
    ├── README.md
    └── prompt-templates.md
```

---

## 🔄 Mises à Jour Futures

### Ajouter des modifications

```bash
cd /tmp/claude-skill-package

# Modifier des fichiers...

# Voir les changements
git status
git diff

# Commit
git add -A
git commit -m "Description des changements"

# Push
git push origin main
```

### Vérifier l'historique

```bash
git log --oneline --graph
```

---

## 👥 Partage avec Collègues

### Lien d'installation direct

Donnez ce lien à vos collègues:

```
https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation#installation
```

### Instructions d'installation (résumé)

```bash
# Installation en une ligne
cd ~/.claude/skills/ && git clone https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git demo-gen-data
```

### Prompt de test

Demandez-leur de tester avec:

```
/demo-gen-data

Objects: Account, Contact
Volume: 5
Context: Tech startup in San Francisco
```

---

## 🛠️ Troubleshooting Déploiement

### Problème: "remote already exists"

```bash
# Supprimer et recréer le remote
git remote remove origin
git remote add origin https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git
```

### Problème: "Authentication failed"

**Option 1: Utiliser GitHub CLI**
```bash
gh auth login
gh auth status
```

**Option 2: Utiliser SSH**
```bash
# Changer le remote vers SSH
git remote set-url origin git@github.com:yannibus/Claude-Skill-AgentforceObjectCreation.git

# Vérifier vos clés SSH
ssh -T git@github.com
```

**Option 3: Utiliser Personal Access Token**
```bash
# Créer un token sur GitHub: Settings → Developer settings → Personal access tokens
# Utiliser HTTPS avec le token comme mot de passe
git remote set-url origin https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git
git push -u origin main
# Username: yannibus
# Password: <votre-token>
```

### Problème: "Updates were rejected"

Cela signifie que le repo GitHub a des commits que vous n'avez pas localement.

**Solution 1: Force push (⚠️ écrase l'historique GitHub)**
```bash
git push -u origin main --force
```

**Solution 2: Merge (préserve l'historique)**
```bash
git pull origin main --rebase
git push -u origin main
```

### Problème: "Repository not found"

Vérifier que le repo existe sur GitHub:
```bash
# Avec gh CLI
gh repo view yannibus/Claude-Skill-AgentforceObjectCreation

# Ou aller sur:
# https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation
```

Si le repo n'existe pas, le créer:
```bash
gh repo create yannibus/Claude-Skill-AgentforceObjectCreation --public --source=. --remote=origin --push
```

---

## 📊 Statistiques du Package

```bash
# Taille totale
du -sh /tmp/claude-skill-package

# Nombre de fichiers
find /tmp/claude-skill-package -type f | wc -l

# Lignes de code
find /tmp/claude-skill-package -name "*.md" -o -name "*.py" -o -name "*.cls" -o -name "*.xml" | xargs wc -l
```

---

## ✅ Checklist de Déploiement

- [ ] Le repo GitHub existe et est accessible
- [ ] Git remote est configuré correctement
- [ ] Tous les fichiers sont commités (git status = clean)
- [ ] Les paths dans SKILL.md et CHECKLIST.md pointent vers ./references/
- [ ] Le fichier prompt-templates.md est présent dans references/
- [ ] Push vers GitHub réussi (git push)
- [ ] README.md s'affiche correctement sur GitHub
- [ ] Les collègues peuvent cloner et installer la skill

---

## 🎉 Après le Déploiement

### Tester l'installation

Sur une autre machine ou dans un nouveau dossier:

```bash
# Simuler l'installation par un collègue
cd /tmp/test-install
git clone https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git demo-gen-data
cd demo-gen-data
ls -la
```

### Partager le lien

- GitHub repo: https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation
- Installation: https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation#installation
- Quick Start: https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/blob/main/QUICKSTART.md

---

## 📞 Support

Si vos collègues ont des problèmes:
- **Installation:** INSTALLATION.md
- **Utilisation:** QUICKSTART.md
- **Exemples:** EXAMPLES.md
- **Issues GitHub:** https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/issues

---

Prêt à déployer!
