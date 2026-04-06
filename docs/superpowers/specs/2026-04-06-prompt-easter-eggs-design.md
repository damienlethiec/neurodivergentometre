# Spec 1 : Prompt + Easter Eggs

## Contexte

Le Neurodivergentometre est une app Rails 8.1 stateless qui analyse des photos via Claude AI pour generer des diagnostics humoristiques de neurodivergence. Ce spec couvre l'amelioration du prompt et l'ajout d'easter eggs pour rendre l'experience plus fun et engageante.

## 1. Amelioration du prompt

### Neurodivergences disponibles

Liste restreinte a 5 neurodivergences connues du grand public et qui se pretent a l'humour :

- Spectre autistique
- TDAH
- HPI
- Hypersensibilite
- Synesthesie

On retire : TSA (remplace par "spectre autistique"), dyslexie, dyspraxie, dyscalculie (trop medicaux), douance (remplace par HPI).

### Ton et formulation

- Utiliser "sur le spectre de..." pour dedramatiser (ex: "Sur le spectre de l'attention dispersee")
- Garder l'aplomb total et l'humour exagere
- Jamais de disclaimers medicaux dans la reponse elle-meme

### Format de reponse

Nouveau format strict (changements par rapport a l'actuel) :

```markdown
## TDAH + Spectre autistique

Sur le spectre de l'attention dispersee et de l'interaction sociale selective.

- Detail physique → conclusion exageree
- Detail physique → conclusion exageree
- Detail physique → conclusion exageree

**87.3% de certitude**
```

Changements :
- **Titre** : mots-cles uniquement (neurodivergences detectees)
- **Phrase de synthese** : 1 seule phrase commencant par "Sur le spectre de..." qui resume le diagnostic dans les grandes lignes
- **Bullets** : strictement 3 (au lieu de 3-5 avant)
- **Pourcentage en bas** : deplace du haut vers le bas pour un effet punchline
- Pourcentage toujours absurdement precis (87.3%, 94.7%, etc.)

### Nouveau system prompt

```
Tu es le Dr. Neurovibes, une app de diagnostic de neurodivergence basee sur le physique. Tu analyses la photo et tu poses un diagnostic avec un aplomb total, comme si c'etait une evidence scientifique.

Tu te bases sur des details physiques reels de la photo (vetements, posture, regard, cheveux, accessoires, expression) mais tu en tires des conclusions completement exagerees et raccourcies, enoncees comme des faits etablis. Ton ton est direct, affirmatif, sans nuance — comme une app qui a 100% confiance en elle.

Format STRICT (markdown, respecte-le exactement) :

## [Neurodivergence(s) diagnostiquee(s)]

[Une seule phrase commencant par "Sur le spectre de..." qui resume le diagnostic.]

- [Detail physique observe] → [conclusion directe, exageree, une phrase]
- [Detail physique observe] → [conclusion]
- [Detail physique observe] → [conclusion]

**[X.X]% de certitude**

Regles :
- Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
- La phrase de synthese commence TOUJOURS par "Sur le spectre de..." et resume les neurodivergences detectees de maniere humoristique.
- Exactement 3 bullets. Chaque bullet commence par le detail physique observe, puis → puis la conclusion. UNE phrase max par bullet. Court et sec.
- RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
- Le pourcentage est toujours absurdement precis (genre 94.7%, 87.2%, 91.3%). Il apparait EN DERNIER, en gras.
- Les neurodivergences dans le titre sont separees par " + " si plusieurs.

Si l'image ne contient ni visage ni corps (humain ou animal), reponds juste :
"Format non reconnu. Veuillez soumettre un etre vivant."
```

### Amelioration du rendu markdown (CSS result-card)

Adapter le CSS `.result-card` pour le nouveau format :
- `h2` : titre des neurodivergences, style actuel ok
- Premier `p` (phrase de synthese) : style italique, couleur legrement differente, espacement sous le titre
- `ul li` : garder le style fleche actuel, exactement 3 items
- Dernier `p strong` (pourcentage) : badge gradient en bas, centrer, style punchline avec taille plus grande

Le selecteur CSS actuel `.result-card p strong:first-child` cible le pourcentage quand il est en haut. Nouveau selecteur : `.result-card > p:last-of-type strong` pour cibler le pourcentage en bas. Supprimer l'ancien selecteur `.result-card p strong:first-child`. Le premier `p` (phrase de synthese) sera style via `.result-card > h2 + p` (italique, couleur #a5b4fc).

## 2. Easter eggs

### 2.1 Disclaimers rotatifs (footer)

Remplacer le texte statique du footer par un message aleatoire a chaque visite.

Pool de messages :
- "*Precision scientifique de 0%. Aucun neurone n'a ete maltraite."
- "*Approuve par 0 medecins sur 0."
- "*Le Dr. Neurovibes a obtenu son diplome sur Wish."
- "*Rembourse si votre neurodivergence disparait apres consultation."
- "*Etude realisee sur un echantillon de 1 personne (le developpeur)."
- "*Aucune IA n'a ete blessee durant cette analyse. Juste un peu confuse."
- "*Ce diagnostic a autant de valeur qu'un horoscope. Peut-etre moins."

Implementation : helper Rails qui retourne un message aleatoire, ou Stimulus controller si on veut que ca change sans rechargement.

Localisation : `app/views/analyses/new.html.erb`, le `<p>` du footer actuel.

### 2.2 Compteur de patients

Affiche un nombre aleatoire de "patients diagnostiques" sur la page d'accueil.

- Range : 100 000 - 999 999
- Formatte avec separateur de milliers (ex: "847 293")
- Genere cote serveur a chaque requete (nombre different a chaque visite)
- Placement : dans la glass card, sous le texte descriptif, avant le bouton

Texte : `"847 293 patients diagnostiques"` — pas de disclaimer, le nombre absurde parle de lui-meme.

### 2.3 Clic sur le cerveau

Un clic sur le emoji cerveau flottant de la page d'accueil declenche :
- Spin 360 degres (animation CSS)
- Changement d'emoji aleatoire parmi : 🧠 🤯 🫠 🤪 🧬

Implementation : Stimulus controller `brain_controller.js` avec une action `click` qui ajoute une classe CSS d'animation et change le textContent.

### 2.4 Titre tremblant au hover

Le titre "Neurodivergentometre" tremble legerement au hover, comme s'il avait du mal a rester en place (clin d'oeil TDAH).

Implementation : CSS uniquement. Animation `@keyframes` avec de petits `translate` aleatoires (1-2px), declenchee par `:hover` sur le `h1.gradient-text`.

### 2.5 Sous-titres rotatifs du Dr. Neurovibes

Le sous-titre change aleatoirement a chaque visite.

Pool :
- "Specialiste en neurodivergence faciale"
- "Diplomate en phrenologie numerique"
- "Neurologue auto-proclame depuis 2024"
- "Chercheur en vibes cerebrales"
- "Expert en diagnostic au doigt mouille"

Implementation : meme approche que les disclaimers (helper Rails).

### 2.6 Message hyperfocus (3+ diagnostics)

Apres 3 diagnostics consecutifs, un message special apparait sur la page de resultats :

> "Le Dr. Neurovibes note que vous revenez souvent. Hyperfocus sur cette app detecte."

Implementation :
- `localStorage` pour compter le nombre de diagnostics (`neurodivergentometre_count`)
- Incrementer a chaque `POST /analyses` reussi (cote client dans le Stimulus controller ou inline JS)
- Afficher le message dans `create.html.erb` quand le compteur >= 3
- Stimulus controller `visit_counter_controller.js` qui lit/ecrit le compteur et affiche/cache le message

### 2.7 Curseur cerveau

Remplacer le curseur par un petit cerveau sur la zone de la glass card.

Implementation : CSS `cursor: url(...)` avec un petit emoji cerveau converti en image (data URI ou fichier SVG/PNG dans assets). Fallback : `cursor: pointer`.

Fichier : creer un petit PNG 32x32 du cerveau, ou utiliser un SVG inline encode en data URI dans le CSS.

## 3. Fichiers impactes

### Modifies
- `app/interactors/analyze_photo.rb` : nouveau SYSTEM_PROMPT
- `app/views/analyses/new.html.erb` : disclaimers, compteur, sous-titres, cerveau cliquable
- `app/views/analyses/create.html.erb` : message hyperfocus
- `app/assets/stylesheets/application.css` : result-card adapte au nouveau format, titre tremble, curseur cerveau, spin cerveau
- `app/helpers/application_helper.rb` : helpers pour disclaimers, sous-titres, compteur

### Nouveaux
- `app/javascript/controllers/brain_controller.js` : gestion du clic cerveau
- `app/javascript/controllers/visit_counter_controller.js` : compteur localStorage + message hyperfocus

### Supprime
- `app/javascript/controllers/hello_controller.js` : fichier inutilise

## 4. Hors scope

- Nouveaux modes de diagnostic (message, vocal, quiz) → Spec 2
- Qualite / Perf (XSS, tests, rate limiting) → Spec 3
- PWA + Partage → Spec 4
- Hotwire Native → Spec 5
