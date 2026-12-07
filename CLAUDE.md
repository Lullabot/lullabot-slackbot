# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Slack bot for the Lullabot workspace built with TypeScript and the Slack Bolt framework. It uses a modular plugin architecture where each feature is implemented as a separate plugin that can be loaded dynamically.

## Common Development Commands

```bash
# Development
npm run dev          # Run in development mode with hot reload (tsx --watch)
npm run build        # Compile TypeScript to JavaScript
npm run watch        # Watch mode compilation (tsc -w)
npm start            # Production mode - builds and runs (node dist/bot.js)

# Testing
npm test             # Run Vitest once (vitest run)
npm test -- -t "Factoids Plugin"  # Run specific test suite

# Utilities  
npm run clean        # Remove dist directory
```

## Architecture Overview

### Plugin System

- **Plugin Loading**: Automatic discovery from `src/plugins/` directory
- **Plugin Interface**: Each plugin exports a default function `(app: App) => Promise<void>`
- **Environment Aware**: Loads `.ts` files in development, `.js` files in production
- **Plugin Registry**: Disable specific plugins via the `DISABLED_PLUGINS` environment variable (deny-list; all load by default)
- **Error Handling**: Individual plugin failures don't crash the entire bot

### Core Components

- **`src/bot.ts`**: Main entry point with plugin loader
- **`src/plugins/`**: Individual feature modules (karma, factoids, help, etc.)
- **`src/services/plugin-registry.ts`**: Controls which plugins are enabled/disabled
- **`src/services/pattern-registry.ts`**: Centralized pattern management with priority system
- **`src/types/index.ts`**: TypeScript interfaces for Plugin, Storage, Command, HelpSection
- **`data/`**: JSON-based persistent storage (team-separated data files)

### Key Plugins

- **factoids.ts**: Store/retrieve Q&A responses with pattern matching
- **karma.ts**: User/item karma tracking with ++ and -- operators  
- **help.ts**: Dynamic help system that documents all plugins
- **hello.ts**: Greeting detection and responses
- **uptime.ts**: Bot status and identification
- **botsnack.ts**: Fun interactions with thank you responses

## Plugin Development Patterns

### Basic Plugin Structure

```typescript
import { App } from '@slack/bolt';
import { Plugin } from '../types';

const myPlugin: Plugin = async (app: App): Promise<void> => {
    // Event handlers here
};

export default myPlugin;
```

### Message Pattern Matching

- Use the PatternRegistryService for conflict detection
- Higher priority patterns checked first
- Thread-aware responses (all plugins should respect threading)
- Proper TypeScript event typing with `GenericMessageEvent` and `AppMentionEvent`

### Data Storage Pattern

- JSON files in `/data` directory
- Team-based file separation: `{teamId}-{pluginName}.json`
- Use Storage interface for consistent data handling
- Graceful file creation if data doesn't exist

## Testing Strategy

- **Vitest**: Runs TypeScript tests directly; config in `vitest.config.ts` (excludes `dist/` and `node_modules/`)
- **Test Location**: `src/**/__tests__/*.test.ts` (plugins and services)
- **Factoid Tests**: Comprehensive pattern matching validation in `src/plugins/__tests__/factoids.test.ts`
- **Test Arrays**: `shouldMatchPatterns` and `shouldNotMatchPatterns` for validation
- **CI**: `.github/workflows/ci.yml` runs build and tests, then boots the production Docker image and checks every plugin loads (`scripts/boot-check.sh`)

## Environment Configuration

Required environment variables:

- `BOT_TOKEN`: Slack Bot User OAuth Token (xoxb-)
- `SLACK_APP_TOKEN`: App-level token (xapp-)
- `CLIENT_SIGNING_SECRET`: Slack app signing secret
- `NODE_ENV`: Set to 'production' for compiled JS, 'development' for tsx

Optional environment variables:

- `DISABLED_PLUGINS`: Comma-separated list of plugins to disable (deny-list)
  - If not set or empty, all plugins are enabled by default
  - New plugins load automatically — you only list the ones to turn off
  - Unknown names (typos) are logged as a warning at startup
  - Example: `DISABLED_PLUGINS=add-prompt` loads everything except `add-prompt`

## Data Persistence

- **Storage Format**: JSON files per team per plugin
- **Location**: `/data` directory (Docker volume mounted)
- **Team Isolation**: Each Slack team gets separate data files
- **Backup Strategy**: File-based storage allows easy backup/restore

## Socket Mode Configuration

Bot uses Slack Socket Mode for real-time events:

- WebSocket connection for instant message delivery
- No webhook URLs needed
- Handles reconnection automatically
- Supports interactive elements (buttons, modals)

## TypeScript Configuration

- **Target**: ES2020 with CommonJS modules
- **Strict Mode**: Full TypeScript strict checking enabled
- **Slack Types**: Uses official `@slack/types` package
- **Module Resolution**: `bundler`, with `module: commonjs` so the plugin loader's dynamic `import()` compiles to `require()`
- **Build Output**: `dist/` directory for production

## GitHub Issue Type Field Management

To update the GitHub issue type field (not labels or project fields), use the GraphQL API:

### Get Available Issue Types
```bash
gh api graphql -f query='
query {
  repository(owner: "Lullabot", name: "lullabot-slackbot") {
    issueTypes(first: 50) {
      nodes {
        id
        name
      }
    }
  }
}'
```

Current issue types and their IDs:
- Task: `IT_kwDOAATm884AAZex`
- Bug: `IT_kwDOAATm884AAZe0`
- Feature: `IT_kwDOAATm884AAZe2`
- Spike: `IT_kwDOAATm884BgDJL`
- Epic: `IT_kwDOAATm884BgDJV`

### Get Issue's Current Type and Node ID
```bash
gh api graphql -f query='
query {
  repository(owner: "Lullabot", name: "lullabot-slackbot") {
    issue(number: ISSUE_NUMBER) {
      id
      issueType {
        name
      }
    }
  }
}'
```

### Update Issue Type
```bash
gh api graphql -f query='
mutation {
  updateIssue(input: {id: "ISSUE_NODE_ID", issueTypeId: "TYPE_ID"}) {
    issue {
      number
      issueType {
        name
      }
    }
  }
}'
```

Example: Update issue #105 to Bug type:
```bash
gh api graphql -f query='
mutation {
  updateIssue(input: {id: "I_kwDOH1dPoM7EVb98", issueTypeId: "IT_kwDOAATm884AAZe0"}) {
    issue {
      number
      issueType {
        name
      }
    }
  }
}'
```

Note: This is different from labels or project fields - it's GitHub's built-in issue type field.
