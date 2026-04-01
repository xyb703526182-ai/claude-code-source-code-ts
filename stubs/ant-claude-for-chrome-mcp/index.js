export const BROWSER_TOOLS = []

function createNoopServer() {
  return {
    setRequestHandler() {},
    async connect() {},
    async close() {},
  }
}

export function createClaudeForChromeMcpServer() {
  return createNoopServer()
}
