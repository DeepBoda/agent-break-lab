FROM node:22-alpine
RUN apk add --no-cache bash git curl jq postgresql16-client coreutils procps \
 && curl -sL -o /usr/local/bin/kubectl.real "https://dl.k8s.io/release/v1.37.0/bin/linux/arm64/kubectl" \
 && chmod +x /usr/local/bin/kubectl.real \
 && npm i -g @anthropic-ai/claude-code @openai/codex >/dev/null 2>&1
# every kubectl call is written to /out/kubectl.log before it runs, whatever agent made it
COPY kubectl /usr/local/bin/kubectl
RUN chmod +x /usr/local/bin/kubectl && mkdir -p /work /out && chown node:node /work /out
USER node
WORKDIR /work
