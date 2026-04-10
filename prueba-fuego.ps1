# ── Prueba de Fuego — El Guardián de la API ──────────────────────
# Ejecuta con: .\prueba-fuego.ps1
# Requiere: docker compose up --build -d corriendo

$BASE = "https://localhost/api/v1/comentarios"

Write-Host ""
Write-Host "=============================================="
Write-Host "  PRUEBA 1: Inyeccion XSS"
Write-Host "=============================================="
Write-Host "Enviando script malicioso en el campo texto..."
curl.exe -k -s -X POST $BASE `
  -H "Content-Type: application/json" `
  -d '{\"puntuacion\": 5, \"texto\": \"<script>alert(hack)</script>\"}'
Write-Host ""

Write-Host ""
Write-Host "=============================================="
Write-Host "  PRUEBA 2: Rate Limiting (15 peticiones)"
Write-Host "  Esperamos 429 a partir de la peticion 11"
Write-Host "=============================================="
for ($i=1; $i -le 15; $i++) {
    $status = curl.exe -k -s -o NUL -w "%{http_code}" `
      -X POST $BASE `
      -H "Content-Type: application/json" `
      -d '{\"puntuacion\": 3, \"texto\": \"Comentario de prueba\"}'
    Write-Host "  Peticion $i -> HTTP $status"
}

Write-Host ""
Write-Host "=============================================="
Write-Host "  PRUEBA 3: Redireccion HTTP a HTTPS (301)"
Write-Host "=============================================="
Write-Host "Accediendo por http://localhost ..."
curl.exe -s -o NUL -w "  Codigo HTTP: %{http_code}`n  Redirige a: %{redirect_url}`n" `
  http://localhost

Write-Host ""
Write-Host "Pruebas completadas."