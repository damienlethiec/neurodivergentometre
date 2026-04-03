# Neurodivergentometre

Le cabinet du Dr. Neurovibes, specialiste mondial autoproclamme de la neurodivergence faciale et corporelle.

Prenez une photo, et le Dr. Neurovibes analysera votre visage (ou celui de votre animal) pour etablir un diagnostic de neurodivergence totalement fictif et humoristique.

## Stack

- Ruby 4.0.2
- Rails 8.1
- Tailwind CSS
- Turbo (Hotwire)
- [ruby_llm](https://rubyllm.com/) (Claude API)

## Setup

```bash
mise install        # installe Ruby 4.0.2
bundle install
cp .env.example .env  # puis renseigner ANTHROPIC_API_KEY
```

## Lancement

```bash
bin/rails server
```

Ouvrir http://localhost:3000

## Tests

```bash
bin/rails test
```

## Architecture

Application stateless, sans base de donnees, sans stockage de fichiers, sans authentification.

Un seul controller (`AnalysesController`), un service (`PhotoAnalyzer`), et deux vues connectees par un Turbo Frame.

La photo est envoyee a Claude via ruby_llm, analysee, et le resultat est affiche. Rien n'est persiste.
