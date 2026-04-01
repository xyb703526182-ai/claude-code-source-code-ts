FROM oven/bun:1.3.11

WORKDIR /app

COPY README.md bun.lock package.json tsconfig.json ./
COPY stubs ./stubs
RUN bun install --frozen-lockfile
COPY src ./src

USER bun

CMD ["bun", "src/entrypoints/cli.tsx", "--help"]
