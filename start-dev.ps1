Write-Host "=== avtoway.by (dev) ===" -ForegroundColor Cyan

Write-Host "[1/3] Prisma Client..." -ForegroundColor Yellow
npx prisma generate
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка prisma generate" -ForegroundColor Red; exit 1 }

Write-Host "[2/3] Схема SQLite..." -ForegroundColor Yellow
npx prisma db push
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка prisma db push" -ForegroundColor Red; exit 1 }

Write-Host "[3/3] Seed..." -ForegroundColor Yellow
npx tsx scripts/seed.ts
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка seed" -ForegroundColor Red; exit 1 }

Write-Host "=== Готово! Запускаю dev-сервер ===" -ForegroundColor Cyan
npm run dev
