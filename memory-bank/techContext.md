# Tech Context: Lullabot Slack Bot

## Core Technologies
- **Language:** TypeScript 6 (`tsconfig.json` is also TypeScript 7 compatible)
- **Runtime:** Node.js 24 (`.nvmrc` and the `Dockerfile` should match)
- **Framework:** Slack Bolt for JS (`@slack/bolt` v5)
- **Package Manager:** npm

## Key Dependencies
- `@slack/bolt`: Core Slack framework
- `@slack/types`: TypeScript types for Slack events/objects
- `dotenv`: Loads environment variables from `.env`
- `datejs`: Used by plugins for date manipulation
- `vitest`: Testing framework
- `tsx`: Runs TypeScript directly in development, with `--watch` for live reload

## Development Setup
- **Install:** `npm install`
- **Run Dev:** `npm run dev` (uses `tsx --watch` for live reload)
- **Build:** `npm run build` (uses `tsc` to compile TS to `dist/`)
- **Run Prod:** `npm start` (runs compiled code with production environment)
- **Testing:** `npm test` (runs Vitest once)

## Environment Variables (.env)
- `BOT_TOKEN`: Slack Bot User OAuth Token (starts with `xoxb`)
- `SLACK_APP_TOKEN`: Slack App-Level Token (starts with `xapp`)
- `CLIENT_SIGNING_SECRET`: Slack App Signing Secret

## Testing
- Vitest runs the TypeScript tests directly (`vitest.config.ts`)
- Test files are located in `src/plugins/__tests__/` and `src/services/__tests__/`
- **Help Plugin**: 5 comprehensive tests covering plugin registration, caching behavior, and error handling
- **Conversions Plugin**: 33 comprehensive tests covering all functionality including threading
- **Factoids Plugin**: Comprehensive test coverage for pattern matching and functionality
- Tests verify pattern matching, command handling, response formatting, caching behavior, and thread handling
- Focus on test-driven development and regression prevention

## Build/Deployment
- TypeScript is compiled to JavaScript in the `dist/` directory via `npm run build`
- Production uses the compiled JavaScript code
- Environment is set to production with `NODE_ENV=production` 
