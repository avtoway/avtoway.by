param([switch]$Dev)

Write-Host "=== Установка avtoway.by ===" -ForegroundColor Cyan

Write-Host "[1] Установка зависимостей..." -ForegroundColor Yellow
npm ci
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка npm ci" -ForegroundColor Red; exit 1 }

Write-Host "[2] Генерация Prisma Client..." -ForegroundColor Yellow
npx prisma generate
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка prisma generate" -ForegroundColor Red; exit 1 }

Write-Host "[3] Схема SQLite..." -ForegroundColor Yellow
npx prisma db push
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка prisma db push" -ForegroundColor Red; exit 1 }

Write-Host "[4] Seed..." -ForegroundColor Yellow
npx tsx scripts/seed.ts
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка seed" -ForegroundColor Red; exit 1 }

Write-Host "=== Установка завершена ===" -ForegroundColor Cyan

if ($Dev) {
  Write-Host "Запускаю dev-сервер..." -ForegroundColor Yellow
  npm run dev
} else {
  Write-Host ""
  Write-Host "Запустить dev-сервер:" -ForegroundColor Yellow
  Write-Host "  npm run dev" -ForegroundColor White
}
