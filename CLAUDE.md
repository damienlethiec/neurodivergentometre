# Neurodivergentometre

## Overview

Stateless Rails 8.1 app (Ruby 4.0.2) that analyzes photos via Claude AI to generate humorous "neurodivergence diagnoses."

## Setup

```bash
mise install
bundle install
```

Set your Anthropic API key in Rails credentials: `bin/rails credentials:edit`

## Running

```bash
bin/dev
```

## Tests

```bash
bundle exec rspec
```

## Linting

```bash
bundle exec rubocop -a
```

## Architecture

- No database, no Active Record, no file storage
- Single controller: `AnalysesController` (new/create)
- Interactor: `AnalyzePhoto` encapsulates the ruby_llm API call
- Views use Turbo Frames (`turbo_frame_tag`) for seamless form/result transitions
- Photos are NOT stored — sent to Claude via ruby_llm, then discarded
- No authentication, no sessions
- Mobile-first design with Tailwind CSS v4 (Tailwind UI components)

## Version management

- Use `mise` (not asdf) for Ruby version management
- Always use latest versions for all gems

## Conventions

- TDD with RSpec (request specs + interactor specs)
- Business logic in interactors (`interactor` gem)
- RuboCop (Rails Omakase) for formatting
- Tailwind UI v4 components from `~/.claude/tailwind-ui/`
- `turbo_frame_tag` helper (not raw `<turbo-frame>` tags)
- Conventional commits
- French for communication, English for code
