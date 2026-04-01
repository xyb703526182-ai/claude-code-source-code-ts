type MacroRuntime = {
  VERSION: string
  BUILD_TIME: string
  PACKAGE_URL: string
  NATIVE_PACKAGE_URL: string
  FEEDBACK_CHANNEL: string
  VERSION_CHANGELOG: string
  ISSUES_EXPLAINER: string
}

const macroGlobals = globalThis as typeof globalThis & {
  MACRO?: MacroRuntime
}

const defaultMacro: MacroRuntime = {
  // Use build metadata so semver comparisons treat source builds as valid,
  // while still making it obvious this is not an official packaged release.
  VERSION: process.env.CLAUDE_CODE_SOURCE_VERSION ?? '999.0.0+source',
  BUILD_TIME: process.env.CLAUDE_CODE_BUILD_TIME ?? '',
  PACKAGE_URL:
    process.env.CLAUDE_CODE_PACKAGE_URL ?? '@anthropic-ai/claude-code',
  NATIVE_PACKAGE_URL:
    process.env.CLAUDE_CODE_NATIVE_PACKAGE_URL ??
    '@anthropic-ai/claude-code-native',
  FEEDBACK_CHANNEL:
    process.env.CLAUDE_CODE_FEEDBACK_CHANNEL ?? '#claude-code',
  VERSION_CHANGELOG: process.env.CLAUDE_CODE_VERSION_CHANGELOG ?? '',
  ISSUES_EXPLAINER:
    process.env.CLAUDE_CODE_ISSUES_EXPLAINER ??
    'Source build fallback: bundled issue explainer is unavailable.',
}

macroGlobals.MACRO = {
  ...defaultMacro,
  ...macroGlobals.MACRO,
}

export const runtimeMacro = macroGlobals.MACRO
