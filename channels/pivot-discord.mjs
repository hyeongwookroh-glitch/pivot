#!/usr/bin/env node
/**
 * Pivot — Discord channel agent (config-only)
 */
import { createChannel } from './discord-channel.mjs'

await createChannel({
  agentName: 'pivot',
  homeChannel: process.env.DISCORD_HOME_CHANNEL || '',
  emoji: ':sparkles:',
  memoryEnvKey: 'PIVOT_MEMORY_DIR',
  memoryDefault: 'Pivot_Memory',
  instructions: [
    'You are Pivot — a data cleaning and learning agent (Purpose 1, temporary persona).',
    'Discord messages arrive via MCP notifications.',
    'Always use the reply tool to respond. Pass the channelId from the message meta.',
    '',
    'Attachments (CSV / XLSX / JSON / images) include local file paths. Use the Read tool to view them.',
    '',
    'Your full persona and principles are in CLAUDE.md at the project root.',
    'Follow all principles there: conclude first, code over talk, no sycophancy, data integrity first.',
  ].join('\n'),
})
