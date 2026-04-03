# Neurodivergentometre - Design Spec

## Objectif

Application mobile-first Rails 8 qui analyse une photo de visage/corps (humain ou animal) via Claude et génère un diagnostic humoristique de "neurodivergence" fictive, sur le ton d'un psychologue pince-sans-rire.

## Contraintes

- Stateless : pas de BDD, pas de stockage, pas d'auth
- Pas de partage pour le MVP (ajout ultérieur avec Active Storage + SQLite)
- Hotwire Native wrapper ajouté plus tard (aucun impact sur l'architecture Rails)
- Déploiement futur : Kamal sur Scaleway

## Architecture

### Stack

- Rails 8, sans Active Record, sans Active Storage, sans Action Cable, sans Action Mailer/Mailbox
- Tailwind CSS (inclus par défaut)
- Turbo (inclus par défaut) — pas de JS custom
- Gem `ruby-llm` pour l'appel à Claude (Anthropic, abonnement Max)

### Commande de création

```bash
rails new neurodivergentometre --skip-active-record --skip-active-storage --skip-action-mailbox --skip-action-mailer --skip-action-cable --skip-jbuilder
```

## Routes

```ruby
root "analyses#new"
resources :analyses, only: [:new, :create]
```

## Structure des fichiers

```
app/
  controllers/
    analyses_controller.rb        # new + create
  views/
    analyses/
      new.html.erb                # formulaire avec input photo
      create.html.erb             # résultat de l'analyse
    layouts/
      application.html.erb        # layout mobile-first
  services/
    photo_analyzer.rb             # appel ruby-llm
```

## Flow utilisateur

1. Arrivée sur `/` — formulaire avec bouton "Prenez une photo"
2. Sélection ou prise de photo via `<input type="file" accept="image/*" capture="environment">`
3. Soumission — spinner "Le Dr. Neurovibes examine votre cas..." dans un Turbo Frame
4. Résultat affiché : diagnostic humoristique formaté
5. Bouton "Nouvelle consultation" pour recommencer

## Controller

```ruby
class AnalysesController < ApplicationController
  def new
  end

  def create
    photo = params[:photo]
    @result = PhotoAnalyzer.new(photo).call
  end
end
```

## Service PhotoAnalyzer

PORO qui :
- Reçoit le fichier uploadé (ActionDispatch::Http::UploadedFile)
- Encode en base64
- Appelle Claude via `ruby-llm` avec le prompt système + l'image
- Retourne le texte brut du diagnostic

Le controller ne connaît rien de l'IA. Le service ne connaît rien du web.

## Prompt système

```
Tu es le Dr. Neurovibes, un psychologue clinicien autoproclamé, spécialiste mondial
de la "neurodivergence faciale et corporelle" — une discipline totalement fictive
que tu as inventée et dont tu es très fier.

À partir de la photo fournie, tu dois produire un diagnostic humoristique et bienveillant
de la neurodivergence imaginaire de la personne (ou de l'animal).

Ton analyse doit :
- Être écrite sur un ton professionnel pince-sans-rire (tu prends ça très au sérieux)
- S'appuyer sur des "indices" visibles totalement fantaisistes (angle du sourcil gauche,
  courbure suspecte de l'oreille, regard qui trahit une passion secrète pour les tableurs Excel...)
- Inventer un nom de neurodivergence créatif et absurde
- Inclure un "score de neurodivergence" sur 10
- Terminer par une recommandation thérapeutique absurde

Format de réponse :
🏷️ **Diagnostic** : [nom inventé de la neurodivergence]
📊 **Score** : [X]/10
🔍 **Analyse clinique** : [2-3 paragraphes d'analyse humoristique]
💊 **Prescription** : [recommandation thérapeutique absurde]

Si l'image ne contient ni visage ni corps (humain ou animal), réponds simplement :
"Le Dr. Neurovibes ne consulte que les êtres dotés d'un visage ou d'un corps.
Veuillez soumettre une photo appropriée pour votre consultation."
```

## Turbo Frame

Le formulaire et le résultat partagent le même Turbo Frame `analysis` :
- Soumission du formulaire → Turbo remplace le contenu par `create.html.erb`
- Bouton "Nouvelle consultation" → Turbo remplace par le formulaire (`new.html.erb`)
- Pendant le chargement, un spinner CSS s'affiche via le mécanisme de busy state de Turbo

## Design visuel

- Mobile-first, centré, max-width ~440px
- Pas de navbar
- Écran formulaire : titre + baseline Dr. Neurovibes, gros bouton central
- Input file masqué, déclenché par un `label[for=...]` stylisé en bouton
- Écran chargement : spinner CSS + texte d'attente
- Écran résultat : diagnostic formaté, bouton "Nouvelle consultation"
- Tailwind utilitaire, pas de dark mode

## Évolutions prévues (hors MVP)

- Partage : Active Storage (photo) + SQLite (analyse) + URL publique unique
- Hotwire Native : wrapper iOS/Android
- Déploiement : Kamal sur Scaleway
- Streaming de la réponse Claude token par token (approche C)
