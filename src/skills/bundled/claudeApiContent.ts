// Source snapshot placeholder: bundled markdown assets are not included.

export const SKILL_MODEL_VARS = {
  OPUS_ID: 'claude-opus-4-6',
  OPUS_NAME: 'Claude Opus 4.6',
  SONNET_ID: 'claude-sonnet-4-6',
  SONNET_NAME: 'Claude Sonnet 4.6',
  HAIKU_ID: 'claude-haiku-4-5',
  HAIKU_NAME: 'Claude Haiku 4.5',
  PREV_SONNET_ID: 'claude-sonnet-4-5',
} satisfies Record<string, string>

export const SKILL_PROMPT = `# claude-api

Use this skill when the user wants to build with the Claude API or Anthropic SDK.
The full bundled documentation was not included in this source snapshot.
`

export const SKILL_FILES: Record<string, string> = {
  'shared/models.md': '# Models\n\nUnavailable in this source snapshot.\n',
  'shared/tool-use-concepts.md':
    '# Tool Use Concepts\n\nUnavailable in this source snapshot.\n',
}
