# Neurodivergentometre

## Overview

Stateless Rails 8.1 app (Ruby 4.0.2) that analyzes photos via Claude AI to generate humorous "neurodivergence diagnoses."

## Setup

```bash
mise install
bundle install
```

Set `ANTHROPIC_API_KEY` in your environment or `.env` file.

## Running

```bash
bin/rails server
```

## Tests

```bash
bin/rails test
```

## Architecture

- No database, no Active Record, no file storage
- Single controller: `AnalysesController` (new/create)
- Service: `PhotoAnalyzer` encapsulates the ruby_llm API call
- Views use Turbo Frames for seamless form/result transitions
- Photos are NOT stored — sent to Claude via ruby_llm, then discarded
- No authentication, no sessions
- Mobile-first design with Tailwind CSS

## Version management

- Use `mise` (not asdf) for Ruby version management
- Always use latest versions for all gems

## Conventions

- TDD: write tests first, then implementation
- Convention over configuration (The Rails Way)
- Conventional commits
- French for communication, English for code
