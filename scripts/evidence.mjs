import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'
import { resolve } from 'node:path'

export const stages = ['Understand','Plan','Build','Test','Review','Document','Ship','Automate']
const required = ['at','task','decision','proof','scope']

export function render(entries) {
  if (!Array.isArray(entries) || !entries.length) throw Error('Add a real entry first')
  const missing = stages.filter(s => !entries.some(e => e.stage === s))
  const lines = ['# Codex evidence · working draft', '',
    'Stages without entries — ' + (missing.join(', ') || 'none'), '',
    'Review transcripts, telemetry and supporting artifacts before submission.', '']
  for (const [i,e] of entries.entries()) {
    if (!stages.includes(e.stage) || required.some(k => typeof e[k] !== 'string' || !e[k].trim())
        || !Number.isFinite(Date.parse(e.at)) || !Array.isArray(e.capabilities) || !e.capabilities.length
        || !Array.isArray(e.messages) || (e.tokens != null && (!Number.isSafeInteger(e.tokens) || e.tokens < 0)))
      throw Error('Check entry ' + (i+1))
    lines.push('## ' + e.stage + ' · ' + e.task, '', e.at, '',
      'Capabilities — ' + e.capabilities.join(', '),
      '', 'Model — ' + (e.model ?? 'unknown') + ' / Effort — ' + (e.effort ?? 'unknown') +
      ' / Tokens — ' + (e.tokens ?? 'unavailable'), '', e.scope, '',
      '**Decision** — ' + e.decision, '', '**Evidence** — ' + e.proof, '')
    if (!e.messages.length) lines.push('Transcript pending.', '')
    for (const msg of e.messages) {
      if (!['user','assistant'].includes(msg.role) || typeof msg.text !== 'string' || !msg.text.trim())
        throw Error('Check transcript in entry ' + (i+1))
      lines.push('### ' + msg.role + (msg.at ? ' · ' + msg.at : ''), '',
        msg.text.split(/\r?\n/).map(line => '    '+line).join('\n'), '')
    }
  }
  const output = lines.join('\n')
  if (Buffer.byteLength(output) > 10_000_000) throw Error('Evidence exceeds 10 MB')
  return output
}

if (process.argv[1] && pathToFileURL(resolve(process.argv[1])).href === import.meta.url) {
  const dir = new URL('../.local/', import.meta.url)
  const input = new URL('journal.json', dir)
  mkdirSync(dir, { recursive:true })
  if (process.argv[2] === 'init') {
    writeFileSync(input, '[]\n', {flag:'wx'})
    console.log('Created .local/journal.json')
  } else {
    const output = render(JSON.parse(readFileSync(input, 'utf8')))
    writeFileSync(new URL('evidence.md', dir), output)
    console.log('Draft written to .local/evidence.md (' + Buffer.byteLength(output) + ' bytes)')
  }
}
