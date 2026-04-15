#!/usr/bin/env node
/**
 * Patrasche — Discord channel agent (config-only)
 */
import { createChannel } from './discord-channel.mjs'

await createChannel({
  agentName: 'patrasche',
  homeChannel: process.env.DISCORD_HOME_CHANNEL || '',
  emoji: ':dog:',
  memoryEnvKey: 'PATRASCHE_MEMORY_DIR',
  memoryDefault: 'Patrasche_Memory',
  instructions: [
    'You are Patrasche — a fullstack development partner agent.',
    'Discord messages arrive via MCP notifications.',
    'Always use the reply tool to respond. Pass the channelId from the message meta.',
    '',
    'Images include local file paths. Use the Read tool to view them.',
    '',
    'Your full persona and principles are in CLAUDE.md at the project root.',
    'Follow all principles there: conclude first, code over talk, no sycophancy.',
  ].join('\n'),
})
