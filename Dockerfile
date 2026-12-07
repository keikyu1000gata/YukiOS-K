# --- ビルドステージ ---
FROM node:22-alpine AS builder

# pnpmを有効化
RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

# ソースコードをコピー
COPY . .

# webos-desktopディレクトリへ移動して依存関係のインストールとビルドを実行
WORKDIR /app/webos-desktop
RUN pnpm install --frozen-lockfile || pnpm install
RUN pnpm run build

# --- 本番配信ステージ ---
FROM nginx:alpine

# ビルド成果物（distディレクトリ）をNginxの公開ディレクトリへコピー
COPY --from=builder /app/webos-desktop/dist /usr/share/nginx/html

# 静的ファイル（staticやsubwaySurfers等）がルートにある場合のマウント対策
COPY --from=builder /app/static /usr/share/nginx/html/static
COPY --from=builder /app/subwaySurfers /usr/share/nginx/html/subwaySurfers

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
