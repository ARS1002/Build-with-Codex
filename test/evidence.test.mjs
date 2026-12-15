import test from 'node:test'
import assert from 'node:assert/strict'
import { render, stages } from '../scripts/evidence.mjs'

const entry = { at:'2026-12-15T09:00:00Z', task:'Check', decision:'Small case',
  stage:'Plan', proof:'Example', scope:'Sample', capabilities:['terminal'], messages:[] }
test('shows gaps and keeps unknown usage distinct from zero', () => {
  assert.match(render([entry]), /Tokens — unavailable/)
  assert.match(render([{...entry,tokens:0}]), /Tokens — 0/)
  assert.match(render([entry]), /Transcript pending/)
  assert.match(render([entry]), /without entries — Understand, Build/)
  assert.match(render(stages.map(stage => ({...entry,stage}))), /without entries — none/)
})
test('rejects empty or invalid records', () => {
  assert.throws(() => render([]))
  for (const patch of [{stage:'Design'},{at:'x'},{proof:''},{tokens:-1},{messages:[{role:'other'}]}])
    assert.throws(() => render([{...entry,...patch}]))
})
test('preserves transcript text as code', () => {
  const messages = [{role:'user', text:'line one\n# second line'}]
  assert.match(render([{...entry,messages}]), /    line one\n    # second line/)
})
test('counts UTF-8 bytes for upload size', () => {
  assert.throws(() => render([{...entry,proof:'₹'.repeat(3_400_000)}]), /10 MB/)
})
