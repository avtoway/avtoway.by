FROM node:22-alpine

WORKDIR /app

ENV NEXT_TELEMETRY_DISABLED=1

# Схема нужна уже на этапе npm ci: postinstall запускает prisma generate.
COPY package.json package-lock.json ./
COPY prisma ./prisma
COPY prisma.config.ts ./
RUN npm ci

COPY . .

# Next.js собирает страницы и импортирует серверную конфигурацию, поэтому часть
# переменных нужна уже на этапе build. Реальные значения передаются из окружения
# Coolify при запуске контейнера, а здесь достаточно заглушек.
ARG YOUTUBE_API_KEY=build-placeholder
ARG YOUTUBE_CHANNEL_ID=build-placeholder
ARG AUTH_SECRET=build-placeholder
ARG ENCRYPTION_KEY=0000000000000000000000000000000000000000000000000000000000000000

RUN mkdir -p data \
  && DATABASE_URL=file:./data/build.db npx prisma db push \
  && YOUTUBE_API_KEY=$YOUTUBE_API_KEY \
     YOUTUBE_CHANNEL_ID=$YOUTUBE_CHANNEL_ID \
     AUTH_SECRET=$AUTH_SECRET \
     ENCRYPTION_KEY=$ENCRYPTION_KEY \
     DATABASE_URL=file:./data/build.db npm run build

ENV NODE_ENV=production

# Приложение работает не от root; запись нужна только в data, backups и uploads.
RUN addgroup -S nodejs \
  && adduser -S nextjs -G nodejs \
  && mkdir -p /app/data /app/backups /app/public/uploads \
  && chown -R nextjs:nodejs /app/data /app/backups /app/public/uploads

USER nextjs

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/api/health >/dev/null || exit 1

# Схема применяется на старте (db push безопасен и не удаляет данные).
CMD ["sh", "-c", "npx prisma db push && npm start"]
