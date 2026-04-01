import { z } from 'zod/v4'
import { buildTool } from '../../Tool.js'

const inputSchema = z.object({}).passthrough()
const outputSchema = z
  .object({
    message: z.string(),
  })
  .passthrough()

export const TUNGSTEN_TOOL_NAME = 'Tungsten'

export const TungstenTool = buildTool({
  name: TUNGSTEN_TOOL_NAME,
  get inputSchema() {
    return inputSchema
  },
  get outputSchema() {
    return outputSchema
  },
  isEnabled() {
    return false
  },
  isConcurrencySafe() {
    return true
  },
  isReadOnly() {
    return true
  },
  async description() {
    return 'Unavailable in this source snapshot.'
  },
  async prompt() {
    return 'This tool is unavailable in this source snapshot.'
  },
  async call() {
    throw new Error('TungstenTool is unavailable in this source snapshot.')
  },
})
