@echo off
title avtoway.by - dev
set DATABASE_URL=file:./data/avtoway.db

echo 1/3 Prisma Client...
call npx prisma generate

echo 2/3 Схема БД...
call npx prisma db push

echo 3/3 Seed...
call npx tsx scripts/seed.ts

echo.
npm run dev

pause
