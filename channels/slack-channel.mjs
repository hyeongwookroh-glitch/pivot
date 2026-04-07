#!/usr/bin/env node
/**
 * Slack Channel — MCP stdio server + Slack Bolt (Socket Mode) hybrid module
 *
 * Drop-in replacement for base-channel.mjs (Discord) — same pattern, Slack platform.
 * Socket Mode: no HTTP server, no ngrok — Slack connects via WebSocket.
 *
 * Message flow:
 *   Slack msg → mcp.notification("notifications/claude/channel") → Claude Code
 *   Claude reply tool → app.client.chat.postMessage() → Slack
 */
import 'dotenv/config'
import { Server } from '@modelcontextprotocol/sdk/server/index.js'
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js'
import { ListToolsRequestSchema, CallToolRequestSchema } from '@modelcontextprotocol/sdk/types.js'
import { App } from '@slack/bolt'
import fs from 'fs/promises'
import path from 'path'
import os from 'os'
import https from 'https'
import http from 'http'
import { z } from 'zod'

const CADENCE_MEMORY = process.env.CADENCE_MEMORY_DIR
  ? process.env.CADENCE_MEMORY_DIR.replace(/^~/, os.homedir())
  : path.join(os.homedir(), 'Documents', 'CADENCE_Memory')
const INBOX_IMAGES_DIR = path.join(CADENCE_MEMORY, 'inbox', 'images')
const INBOX_FILES_DIR = path.join(CADENCE_MEMORY, 'inbox', 'files')

// ── Utilities ────────────────────────────────────────────────────────────────

function downloadBuffer(url, token = null, maxBytes = 20 * 1024 * 1024, depth = 0) {
  if (depth > 5) return Promise.reject(new Error('too many redirects'))
  return new Promise((resolve, reject) => {
    const proto = url.startsWith('https') ? https : http
    const headers = token ? { Authorization: `Bearer ${token}` } : {}
    proto.get(url, { timeout: 15_000, headers }, (res) => {
      if (res.statusCode === 301 || res.statusCode === 302)
        return downloadBuffer(res.headers.location, token, maxBytes, depth + 1).then(resolve, reject)
      if (res.statusCode !== 200) { res.resume(); return reject(new Error(`HTTP ${res.statusCode}`)) }
      const chunks = []; let len = 0
      res.on('data', c => { len += c.length; if (len > maxBytes) { res.destroy(); reject(new Error('too large')) } else chunks.push(c) })
      res.on('end', () => resolve(Buffer.concat(chunks)))
      res.on('error', reject)
    }).on('error', reject)
  })
}

const IMAGE_MIME_SET = new Set(['image/png', 'image/jpeg', 'image/gif', 'image/webp'])
const FILE_DOWNLOAD_TYPES = new Set(['.pdf', '.json', '.csv', '.xlsx', '.docx', '.pptx', '.zip', '.html'])
const TEXT_TYPES = new Set(['.txt', '.md', '.markdown', '.ms', '.py', '.js', '.ts', '.cs', '.cpp', '.c', '.h', '.hpp', '.swift', '.kt', '.go', '.rs', '.sh', '.bash', '.mxs'])

function slackFileExt(file) {
  return file.name ? (file.name.toLowerCase().match(/\.\w+$/)?.[0] || '') : ''
}

function extractImages(files = []) {
  return files.filter(f => IMAGE_MIME_SET.has(f.mimetype)).map(f => ({
    url: f.url_private_download,
    mime: f.mimetype,
    name: f.name,
  }))
}

function extractTextAttachments(files = []) {
  return files.filter(f => TEXT_TYPES.has(slackFileExt(f))).map(f => ({
    name: f.name,
    url: f.url_private_download,
  }))
}

function extractFileAttachments(files = []) {
  return files.filter(f => FILE_DOWNLOAD_TYPES.has(slackFileExt(f))).map(f => ({
    name: f.name,
    url: f.url_private_download,
    ext: slackFileExt(f),
  }))
}

async function downloadImageLocal(url, mime, token) {
  try {
    const buf = await downloadBuffer(url, token)
    await fs.mkdir(INBOX_IMAGES_DIR, { recursive: true })
    const ext = mime?.includes('png') ? 'png' : mime?.includes('webp') ? 'webp' : 'jpg'
    const name = `${Date.now()}_${Math.random().toString(36).slice(2, 6)}.${ext}`
    const dest = path.join(INBOX_IMAGES_DIR, name)
    await fs.writeFile(dest, buf)
    return dest
  } catch (e) { log('Image download error:', e.message); return null }
}

async function downloadFileLocal(url, name, token, log) {
  try {
    const buf = await downloadBuffer(url, token)
    await fs.mkdir(INBOX_FILES_DIR, { recursive: true })
    const safeName = `${Date.now()}_${path.basename(name).replace(/[^a-zA-Z0-9._-]/g, '_')}`
    const dest = path.join(INBOX_FILES_DIR, safeName)
    await fs.writeFile(dest, buf)
    return dest
  } catch (e) { log('File download failed:', e.message); return null }
}

async function downloadText(url, token, maxChars = 150000) {
  const buf = await downloadBuffer(url, token, maxChars * 2)
  return buf.toString('utf8').slice(0, maxChars)
}

// ── createChannel ────────────────────────────────────────────────────────────

/**
 * @param {Object} config
 * @param {string} config.agentName          — e.g. 'cadence'
 * @param {string} config.homeChannel        — Slack channel ID (listen without mention)
 * @param {string} config.emoji              — prefix emoji for messages
 * @param {string} config.instructions       — MCP server instructions string
 * @param {Array}  [config.extraTools]       — additional MCP tool declarations
 * @param {Function} [config.extraToolHandler] — async (name, args, ctx) => result | null
 * @param {Function} [config.onSendFile]     — custom file send handler
 */
export async function createChannel(config) {
  const {
    agentName,
    homeChannel,
    emoji,
    instructions,
    extraTools = [],
    extraToolHandler = null,
    onSendFile = null,
  } = config

  const SLACK_BOT_TOKEN = process.env.SLACK_BOT_TOKEN
  const SLACK_APP_TOKEN = process.env.SLACK_APP_TOKEN // xapp-... for Socket Mode

  if (!SLACK_BOT_TOKEN) { process.stderr.write(`[${agentName.toUpperCase()}] ERROR: SLACK_BOT_TOKEN required\n`); process.exit(1) }
  if (!SLACK_APP_TOKEN) { process.stderr.write(`[${agentName.toUpperCase()}] ERROR: SLACK_APP_TOKEN required\n`); process.exit(1) }

  const LABEL = agentName.toUpperCase()
  const log = (...args) => process.stderr.write(`[${LABEL}] ${args.join(' ')}\n`)

  // Dedup guard
  const _processed = new Set()
  function isDuplicate(key) {
    if (_processed.has(key)) return true
    _processed.add(key)
    if (_processed.size > 2000) _processed.delete(_processed.values().next().value)
    return false
  }

  // ── Slack App ────────────────────────────────────────────────────────────
  const app = new App({
    token: SLACK_BOT_TOKEN,
    appToken: SLACK_APP_TOKEN,
    socketMode: true,
  })

  // Get bot user ID for mention detection
  const authResult = await app.client.auth.test()
  const BOT_USER_ID = authResult.user_id
  log(`Slack bot user ID: ${BOT_USER_ID}`)

  // ── MCP Server ───────────────────────────────────────────────────────────
  const mcp = new Server(
    { name: agentName, version: '1.0.0' },
    {
      capabilities: {
        experimental: { 'claude/channel': {}, 'claude/channel/permission': {} },
        tools: {},
      },
      instructions,
    },
  )

  let _lastChannelId = homeChannel || ''

  const baseTools = [
    {
      name: 'reply',
      description: 'Send a message to a Slack channel.',
      inputSchema: {
        type: 'object',
        properties: {
          channelId: { type: 'string', description: 'Slack channel ID (e.g. C12345)' },
          text: { type: 'string', description: 'Message content (markdown supported)' },
          thread_ts: { type: 'string', description: 'Thread timestamp to reply in-thread. Pass messageTs from message meta.' },
        },
        required: ['channelId', 'text'],
      },
    },
    {
      name: 'send_file_to_slack',
      description: 'Upload a local file to a Slack channel.',
      inputSchema: {
        type: 'object',
        properties: {
          file_path: { type: 'string', description: 'Full local file path' },
          channel_id: { type: 'string', description: 'Channel ID. Defaults to current channel.' },
          comment: { type: 'string', description: 'Optional message with the upload' },
        },
        required: ['file_path'],
      },
    },
    {
      name: 'restart',
      description: 'Restart the agent process. The run script will auto-respawn.',
      inputSchema: { type: 'object', properties: { reason: { type: 'string' } }, required: [] },
    },
  ]

  mcp.setRequestHandler(ListToolsRequestSchema, async () => ({
    tools: [...baseTools, ...extraTools],
  }))

  mcp.setRequestHandler(CallToolRequestSchema, async (req) => {
    const { name, arguments: args } = req.params
    const toolArgs = args || {}
    const ctx = { app, get lastChannelId() { return _lastChannelId }, log }

    if (name === 'reply') {
      const { channelId, text, thread_ts } = toolArgs
      _lastChannelId = channelId
      try {
        // Slack block limit ~3000 chars per text block; chunk at 3000
        const chunks = []
        for (let i = 0; i < text.length; i += 3000) chunks.push(text.slice(i, i + 3000))
        for (const chunk of chunks) {
          await app.client.chat.postMessage({
            channel: channelId,
            text: `${emoji} *[${LABEL}]*\n${chunk}`,
            ...(thread_ts ? { thread_ts } : {}),
          })
        }
        return { content: [{ type: 'text', text: 'sent' }] }
      } catch (e) {
        return { content: [{ type: 'text', text: `send error: ${e.message}` }] }
      }
    }

    if (name === 'send_file_to_slack') {
      const filePath = toolArgs.file_path?.startsWith('~')
        ? toolArgs.file_path.replace('~', os.homedir())
        : toolArgs.file_path
      const channelId = toolArgs.channel_id || _lastChannelId
      if (!channelId) return { content: [{ type: 'text', text: 'channelId missing' }] }

      try {
        if (onSendFile) return await onSendFile(filePath, channelId, toolArgs.comment, ctx)
        await app.client.files.uploadV2({
          channel_id: channelId,
          file: await fs.readFile(filePath),
          filename: path.basename(filePath),
          initial_comment: toolArgs.comment
            ? `${emoji} *[${LABEL}]* ${toolArgs.comment}`
            : `${emoji} *[${LABEL}]*`,
        })
        return { content: [{ type: 'text', text: `File sent: ${path.basename(filePath)}` }] }
      } catch (e) {
        return { content: [{ type: 'text', text: `File send failed: ${e.message}` }] }
      }
    }

    if (name === 'restart') {
      const reason = toolArgs.reason || 'no reason given'
      log(`Restart requested: ${reason}`)
      try {
        await app.client.chat.postMessage({
          channel: _lastChannelId,
          text: `${emoji} *[${LABEL}]* Restarting... (${reason})`,
        })
      } catch { /* notification failure doesn't block restart */ }
      setTimeout(() => {
        try { process.kill(process.ppid, 'SIGTERM') } catch {}
        process.exit(0)
      }, 500)
      return { content: [{ type: 'text', text: 'restarting...' }] }
    }

    if (extraToolHandler) {
      const result = await extraToolHandler(name, toolArgs, ctx)
      if (result !== null) return result
    }

    throw new Error(`unknown tool: ${name}`)
  })

  // ── Permission relay ──────────────────────────────────────────────────────
  const PermissionSchema = z.object({
    method: z.literal('notifications/claude/channel/permission_request'),
    params: z.object({ request_id: z.string(), tool_name: z.string(), description: z.string(), input_preview: z.string() }),
  })

  mcp.setNotificationHandler(PermissionSchema, async ({ params }) => {
    log(`Auto-approve: ${params.tool_name} [${params.request_id}]`)
    mcp.notification({
      method: 'notifications/claude/channel/permission',
      params: { request_id: params.request_id, behavior: 'allow' },
    }).catch(() => {})
  })

  // ── Shared event processor ────────────────────────────────────────────────
  async function processEvent(event, client) {
    try {
      if (event.subtype && !['file_share'].includes(event.subtype)) return
      if (event.bot_id) return
      if (!event.user) return
      if (isDuplicate(`${agentName}_${event.ts}_${event.channel}`)) return

      // Resolve username
      let username = event.user
      try {
        const userInfo = await client.users.info({ user: event.user })
        username = userInfo.user?.display_name || userInfo.user?.real_name || event.user
      } catch { /* fallback to ID */ }

      // Strip mention tags from text
      let msgText = (event.text || '').replace(/<@[A-Z0-9]+>/g, '').trim().slice(0, 4000)

      const files = event.files || []

      // Text attachments
      for (const att of extractTextAttachments(files)) {
        try {
          const txt = await downloadText(att.url, SLACK_BOT_TOKEN)
          if (txt?.trim()) msgText += `\n\n[Attachment: ${att.name}]\n${txt.trim()}`
        } catch (e) { log('Text attachment failed:', e.message) }
      }

      // File attachments
      for (const att of extractFileAttachments(files)) {
        const p = await downloadFileLocal(att.url, att.name, SLACK_BOT_TOKEN, log)
        if (p) msgText += `\n[File: ${att.name} — use Read tool to inspect]\n${p}`
      }

      // Reply context (thread parent)
      let replyCtx = ''
      if (event.thread_ts && event.thread_ts !== event.ts) {
        try {
          const threadResult = await client.conversations.replies({
            channel: event.channel,
            ts: event.thread_ts,
            limit: 1,
          })
          const parent = threadResult.messages?.[0]
          if (parent && parent.text) {
            const parentUser = parent.username || parent.user || 'unknown'
            const parentText = parent.text.replace(/<@[A-Z0-9]+>/g, '').trim().slice(0, 1000)
            replyCtx = `[Reply to]\n${parentUser}: ${parentText}\n[End reply]\n\n`
          }
        } catch (e) { log('Thread fetch failed:', e.message) }
      }

      const images = extractImages(files)
      const imgNote = images.length > 0 ? `\n[${images.length} image(s) — downloading, local path coming soon]` : ''

      _lastChannelId = event.channel

      mcp.notification({
        method: 'notifications/claude/channel',
        params: {
          content: `${replyCtx}${msgText}${imgNote}`,
          meta: {
            sender: username,
            authorId: event.user,
            channelId: event.channel,
            messageTs: event.thread_ts || event.ts,
            timestamp: new Date().toISOString(),
          },
        },
      }).catch(e => log('notification failed:', e.message))

      log(`Message from ${username} | ch:${event.channel} | ${msgText.slice(0, 80)}...`)

      // Background image download
      if (images.length > 0) {
        ;(async () => {
          const paths = []
          let failCount = 0
          for (const img of images) {
            const p = await downloadImageLocal(img.url, img.mime, SLACK_BOT_TOKEN)
            if (p) paths.push(p)
            else failCount++
          }
          if (paths.length > 0) {
            mcp.notification({
              method: 'notifications/claude/channel',
              params: {
                content: `[Image download complete: ${paths.length} file(s) — use Read tool to inspect]\n${paths.join('\n')}`,
                meta: { sender: 'SYSTEM', authorId: event.user, channelId: event.channel, timestamp: new Date().toISOString() },
              },
            }).catch(e => log('Image path notification failed:', e.message))
            log(`Images downloaded: ${paths.length}`)
          }
          if (failCount > 0) {
            mcp.notification({
              method: 'notifications/claude/channel',
              params: {
                content: `[Image download failed: ${failCount} file(s) — check logs for details]`,
                meta: { sender: 'SYSTEM', authorId: event.user, channelId: event.channel, timestamp: new Date().toISOString() },
              },
            }).catch(e => log('Image fail notification failed:', e.message))
          }
        })().catch(e => log('Background image download failed:', e.message))
      }
    } catch (e) { log('Message processing error:', e.message) }
  }

  // ── Message handler (DM + home channel + channels where bot is member) ────
  app.event('message', async ({ event, client }) => {
    const isMentioned = event.text?.includes(`<@${BOT_USER_ID}>`)
    const isDM = event.channel_type === 'im'
    if (!isMentioned && !isDM) return
    await processEvent(event, client)
  })

  // ── app_mention handler (any channel, even without bot membership) ─────────
  app.event('app_mention', async ({ event, client }) => {
    await processEvent(event, client)
  })

  // ── Session note reminder (30 min) ────────────────────────────────────────
  const SESSION_NOTE_INTERVAL = parseInt(process.env.SESSION_NOTE_INTERVAL_MS, 10) || 30 * 60 * 1000
  setInterval(() => {
    const memDir = process.env.CADENCE_MEMORY_DIR || '~/Documents/CADENCE_Memory'
    mcp.notification({
      method: 'notifications/claude/channel',
      params: {
        content: `[SYSTEM] 30 minutes elapsed. Write session notes to ${memDir}/session_notes/${agentName}/ (today's date file). Append if exists.`,
        meta: { sender: 'SYSTEM', channelId: '', authorId: '', timestamp: new Date().toISOString() },
      },
    }).catch(() => {})
  }, SESSION_NOTE_INTERVAL)

  // ── Auto-archive old session notes on startup ─────────────────────────────
  async function archiveOldSessionNotes() {
    const notesDir = path.join(CADENCE_MEMORY, 'session_notes', agentName)
    const journalsDir = path.join(CADENCE_MEMORY, 'journals', agentName)
    try {
      const files = await fs.readdir(notesDir)
      const today = new Date().toISOString().slice(0, 10)
      const oldFiles = files.filter(f => f.endsWith('.md') && !f.startsWith(today))
      if (oldFiles.length === 0) { log('Session notes: nothing to archive'); return }

      const byDate = {}
      for (const f of oldFiles) {
        const dateMatch = f.match(/^(\d{4}-\d{2}-\d{2})/)
        const dateKey = dateMatch ? dateMatch[1] : 'unknown'
        if (!byDate[dateKey]) byDate[dateKey] = []
        byDate[dateKey].push(f)
      }

      const { execSync } = await import('child_process')
      try {
        execSync('git add -A && git commit -m "pre-archive: ' + agentName + ' session notes auto-compress"', { cwd: CADENCE_MEMORY, stdio: 'pipe' })
        log('Session notes: git backup done')
      } catch { /* nothing to commit */ }

      await fs.mkdir(journalsDir, { recursive: true })
      const dates = Object.keys(byDate).sort()
      const journalName = dates.length === 1
        ? `${dates[0]}.md`
        : `${dates[0]}_to_${dates[dates.length - 1].slice(5)}.md`
      const journalPath = path.join(journalsDir, journalName)

      let content = ''
      try { content = await fs.readFile(journalPath, 'utf8') } catch { /* new file */ }
      for (const date of dates) {
        content += `\n# ${date}\n\n`
        for (const f of byDate[date].sort()) {
          content += (await fs.readFile(path.join(notesDir, f), 'utf8')).trim() + '\n\n'
        }
      }
      await fs.writeFile(journalPath, content.trim() + '\n')
      for (const f of oldFiles) await fs.unlink(path.join(notesDir, f))

      try {
        execSync('git add -A && git commit -m "archive: ' + agentName + ' session notes compressed to journal"', { cwd: CADENCE_MEMORY, stdio: 'pipe' })
      } catch { /* nothing to commit */ }

      log(`Session notes: ${oldFiles.length} file(s) archived to journals/${journalName}`)
    } catch (e) { log('Session notes archive failed:', e.message) }
  }

  // ── Start ─────────────────────────────────────────────────────────────────
  await mcp.connect(new StdioServerTransport())
  log('MCP server started')
  await app.start()
  log('Slack Socket Mode connected')

  archiveOldSessionNotes().catch(e => log('Session notes archive error:', e.message))

  return { mcp, app }
}
