# Lullabot Slack Bot

A Slack bot built with the [Bolt framework](https://tools.slack.dev/bolt-js/) that provides various utility functions for the Lullabot Slack workspace.

This provides a modular architecture for adding new features to the bot.

## Development

### Prerequisites

- Node.js (v18 or higher recommended)
- npm
- A Slack workspace with admin access
- Slack bot token and app-level token

### Setup

1. Clone the repository
2. Install dependencies:

```bash
npm install
```

3. Create a new Slack app at https://api.slack.com/apps/

4. Configure the app using the provided `slack-app-manifest.json` file

5. Create an app-level token with these scopes:
   - connections:write
   - authorizations:read 
   - app_configurations:write
   This will be your `SLACK_APP_TOKEN` (starts with xapp-)

6. Under OAuth & Permissions:
   - Click "Install to Workspace" to get the OAuth token
   - Copy the Bot User OAuth Token - this will be your `BOT_TOKEN` (starts with xoxb-)

7. Under Basic Information:
   - Find "Signing Secret" in App Credentials section
   - Copy the signing secret - this will be your `CLIENT_SIGNING_SECRET`


8. Create a `.env` file in the root directory with your Slack tokens:

```
BOT_TOKEN=xoxb-your-bot-token
SLACK_APP_TOKEN=xapp-your-app-token
CLIENT_SIGNING_SECRET=your-signing-secret
SLACK_SHARED_SECRET=your-shared-secret-for-prompt-library
GITHUB_TOKEN=your-github-personal-access-token
```

### Development Commands

```bash
npm run dev      # Run in development mode with tsx (hot reload)
npm run build    # Build TypeScript to JavaScript
npm start        # Build and run the production version
npm run watch    # Watch for changes and rebuild
```

### Creating New Plugins

Plugins are written in TypeScript and should be placed in the `src/plugins` directory. Each plugin should:

1. Import required types:

```typescript
import { App } from '@slack/bolt';
import { Plugin } from '../types';
```

2. Export a default function that implements the Plugin type:

```typescript
const myPlugin: Plugin = async (app: App): Promise<void> => {
    // Your plugin code here
};

export default myPlugin;
```

3. Use proper type annotations for Slack events:

```typescript
import { GenericMessageEvent } from '@slack/types/dist/events/message';
import { AppMentionEvent } from '@slack/types/dist/events/app';

app.message(/pattern/, async ({ message, say }) => {
    const msg = message as GenericMessageEvent;
    // Handle message
});
```

## Plugins

### Help

Access documentation and command information for all bot features.

Features:
- Lists all available plugins and their commands
- Provides detailed help for specific plugins
- Responds in threads for better organization
- Supports multiple query formats

Examples:
```
@bot help                 # Show all commands
@bot commands             # Show all commands
@bot plugins              # List available plugins
@bot help factoids        # Show factoids help
@bot help karma           # Show karma help
```

### Factoids

Store and retrieve custom responses for frequently asked questions or common information.

Features:
- Store and retrieve custom responses
- Support for direct responses and templated replies
- Update or append to existing factoids
- Interactive buttons for managing factoid updates
- Delete factoids with the 'forget' command
- Trigger factoids by starting a message with the keyword followed by ? or !

Examples:

**Query a factoid:**
```
sales?                   # Show the "sales" factoid
@username?              # Show factoid for a user
documentation!          # Show the "documentation" factoid (! works same as ?)
```

**Manage factoids:**
```
!factoid: list          # List all available factoids
@bot X is Y             # Set a new factoid
@bot X is <reply>Y      # Set a factoid with direct reply
@bot forget X           # Delete a factoid
```

When setting a factoid, you can use `<reply>` to make the bot respond with just the content instead of "X is Y":
- Without reply: "sales is Check out https://sales.example.com"
- With reply: "Check out https://sales.example.com"

**Thread Support:**
- All factoid responses respect message threading
- Updates and management happen in threads when triggered from a thread

### Karma System

Track and manage karma points for users and things in your Slack workspace.

Features:
- Give or take karma points using ++ or --
- Query karma levels for users or items
- Prevents self-karma manipulation
- Supports user mentions and plain text
- Persistent storage per team
- Thread-aware responses

Examples:

**Give/Take Karma:**
```
@user++                    # Give karma to user
@user--                    # Take karma from user
cats++                     # Give karma to thing
tacos--                    # Take karma from thing
:emoji:++                  # Give karma to emoji
```

**Query Karma:**
```
karma @user               # Query user's karma
karma cats               # Query thing's karma
@bot karma @user         # Query via mention
```

Note: Users cannot give or take karma from themselves.

### Greetings

- Responds to various greeting patterns
- Adds wave reactions to greetings
- Supports both direct messages and mentions
- Fallback to text responses if reactions fail

Examples:

- `hello!`
- `hey!`
- `hi!`
- `:wave:`

### Uptime

- Reports bot uptime statistics
- Shows bot identification information
- Responds to various identity queries

Examples:

- `uptime`
- `identify yourself`
- `who are you`
- `what is your name`

### Botsnack

Give the bot a treat and receive a message of gratitude!

Features:
- Responds to "botsnack" with random thank you messages
- Supports both direct messages and mentions
- Includes emoji reactions

Examples:
```
botsnack              # Give the bot a snack
@bot botsnack         # Give the bot a snack (with mention)
```

### Add Prompt

Submit valuable Slack messages as prompts to the Lullabot prompt library for future reference and sharing.

Features:
- Takes a Slack message permalink and submits it to the prompt library
- Captures original message content, author, and invoker information
- Validates permalink format and fetches message details
- Secure integration with GitHub repository dispatch system

Examples:
```
@bot add-prompt https://workspace.slack.com/archives/C1234567890/p1234567890123456
```

**Setup Requirements:**
- `SLACK_SHARED_SECRET` environment variable must be configured
- `GITHUB_TOKEN` environment variable with a GitHub Personal Access Token
- Shared secret must match the one configured in the prompt_library repository

**GitHub Token Setup (Recommended: Fine-grained):**
1. Go to https://github.com/settings/personal-access-tokens/fine-grained
2. Click "Generate new token"
3. Give it a descriptive name (e.g., "Lullabot Slack Bot - Add Prompt")
4. Set expiration as desired (90 days recommended)
5. Under "Repository access", select "Selected repositories" → choose `Lullabot/prompt_library`
6. Grant these **minimum required** repository permissions:
   - ✅ **Issues: Write** (to create issues from Slack prompts)
   - ✅ **Metadata: Read** (to access basic repository information)
   - ✅ **Contents: Write** (to read/write repository contents)
7. Click "Generate token" and copy the token (starts with `github_pat_`)
8. Add to your `.env` file: `GITHUB_TOKEN=github_pat_your_token_here`

**Alternative: Classic Personal Access Token:**
1. Go to https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Select these scopes:
   - ✅ `repo` (full control of private repositories)
   - ✅ `workflow` (update GitHub Action workflows)
4. Add to your `.env` file: `GITHUB_TOKEN=ghp_your_token_here`



## Data Storage

The bot uses file-based JSON storage in the `data` directory for:

- Karma points
- Factoids
- Each team's data is stored in separate files

## Plugin Architecture

The bot uses a modular plugin system. Each feature is implemented as a separate plugin in the `plugins` directory. New functionality can be added by creating new plugin files.

### Plugin Configuration

Plugins can be selectively disabled using the `DISABLED_PLUGINS` environment variable. This is a **deny-list**: every plugin loads unless you list it here, so newly added plugins are enabled automatically without touching each deployment's config. This is useful for:
- Different deployment environments (e.g., production vs. staging)
- Organization-specific configurations (e.g., Lullabot vs. Tugboat)
- Testing without a specific plugin during development

**Examples:**

Disable specific plugins:
```bash
DISABLED_PLUGINS=add-prompt,conversions
```

Enable all plugins (default behavior):
```bash
# Don't set DISABLED_PLUGINS or leave it empty
```

Any name in `DISABLED_PLUGINS` that doesn't match a real plugin is logged as a warning at startup, so typos don't silently do nothing.

**Available plugins:**
- `karma` - Karma tracking system
- `factoids` - Q&A storage and retrieval
- `help` - Help and documentation
- `uptime` - Bot uptime and identity
- `botsnack` - Fun interactions
- `hello` - Greeting responses
- `conversions` - Unit conversions
- `add-prompt` - Submit messages to prompt library

## Contributing

1. Create a new plugin file in the `plugins` directory
2. Export an async function that takes the Bolt app instance as a parameter
3. Use Bolt's event system to handle messages and interactions
4. Follow existing patterns for data storage and error handling

## Testing

### Factoid Pattern Testing

The factoid plugin includes a test suite that verifies the pattern matching functionality works correctly. This ensures the bot correctly identifies which messages should trigger factoid lookups and which should be ignored.

#### Running the Tests

To run the factoid tests:

```bash
npm test
```

This will run all test suites, including the factoid pattern tests.

To run just the factoid tests:

```bash
npm test -- -t "Factoids Plugin"
```

#### Adding New Test Patterns

The test patterns are defined in two arrays in `src/plugins/__tests__/factoids.test.ts`:

1. `shouldMatchPatterns` - Patterns that SHOULD trigger a factoid lookup
2. `shouldNotMatchPatterns` - Patterns that should NOT trigger a factoid lookup

To add new test patterns:

1. Open `src/plugins/__tests__/factoids.test.ts`
2. Add your new pattern to the appropriate array:

```typescript
// Use these patterns to test if the factoid plugin would trigger
const shouldMatchPatterns = [
    'factoid?',
    'factoid!',
    // Add your new MATCHING pattern here
    'your-new-pattern?'
];

// These patterns should NOT trigger the factoid plugin
const shouldNotMatchPatterns = [
    'factoid ?',
    'factoid !',
    // Add your new NON-MATCHING pattern here
    'your new pattern that should not match?'
];
```

3. Update the corresponding documentation in `src/tests/factoids-pattern-tests.md` to keep it in sync with the actual tests.

The current pattern matching rules are:

1. Messages ending with `?` or `!` with no space before the punctuation will trigger factoid lookup
2. User mentions followed by additional text are ignored
3. Messages with more than 5 words are considered too complex and ignored
4. Messages with a space before the final punctuation are ignored

#### Modifying Pattern Logic

The pattern matching logic is implemented in two places:

1. `src/plugins/__tests__/factoids.test.ts` in the `shouldTriggerFactoid` function (for testing)
2. `src/plugins/factoids.ts` in the message handler

If you need to change how patterns are matched, make sure to update both locations to keep them in sync.

## Maintenance

- Logs are output to console
- Plugin loading errors are handled gracefully
- Data files are stored in JSON format for easy debugging
- Each plugin handles its own error cases

## Dependencies

- @slack/bolt: Slack Bolt framework
- datejs: Date parsing and formatting
- dotenv: Environment variable management

## Security

### Environment Variables

**⚠️ CRITICAL: Never commit `.env` files to version control.**

This project uses environment variables for sensitive configuration:
- `BOT_TOKEN` - Slack Bot User OAuth Token (xoxb-*)
- `SLACK_APP_TOKEN` - App-level token (xapp-*)
- `CLIENT_SIGNING_SECRET` - Slack app signing secret
- `GITHUB_TOKEN` - GitHub Personal Access Token
- `SLACK_SHARED_SECRET` - Shared secret for prompt library
- `DISABLED_PLUGINS` (optional) - Comma-separated list of plugins to disable (e.g., `add-prompt,conversions`). If not set, all plugins are enabled by default.

### Security Features

✅ **Implemented Security Measures:**
- Comprehensive sensitive data redaction in logging
- `.env` files excluded from version control
- Pre-commit hooks for secret scanning
- Automated security audits in CI/CD
- Dependency vulnerability monitoring with Dependabot

### Development Security Best Practices

1. **Secrets Management:**
   - Use `.env` files for local development only
   - Never hardcode secrets in source code
   - Rotate tokens regularly
   - Use environment-specific secrets in production

2. **Pre-commit Security:**
   ```bash
   # Pre-commit hooks automatically run:
   npx lint-staged    # Secret scanning on staged files
   npm audit --audit-level=high --production # Production dependency vulnerabilities
   npm test           # Test suite
   ```

3. **Dependency Security:**
   - Run `npm audit` before commits
   - Review and approve Dependabot security updates
   - Monitor GitHub security advisories

4. **Production Deployment:**
   - Use secret management services (AWS Secrets Manager, etc.)
   - Enable audit logging
   - Implement rate limiting
   - Use HTTPS-only endpoints

### Reporting Security Issues

Please report security vulnerabilities through:
- GitHub Security Advisory (preferred)
- Private communication with maintainers

**Do not report security issues in public issues.**

For detailed API documentation and examples, refer to the [Slack Bolt documentation](https://slack.dev/bolt-js).
