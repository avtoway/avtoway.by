Write-Host "=== avtoway.by ===" -ForegroundColor Cyan

Write-Host "[1/3] Prisma Client..." -ForegroundColor Yellow
npx prisma generate

Write-Host "[2/3] Схема SQLite..." -ForegroundColor Yellow
npx prisma db push

Write-Host "[3/3] Seed..." -ForegroundColor Yellow
npx tsx scripts/seed.ts

Write-Host "=== Запуск dev-сервера ===" -ForegroundColor Cyan
npm run dev

pause
