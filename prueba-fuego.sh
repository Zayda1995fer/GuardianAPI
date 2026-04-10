$BASE = "https://localhost/api/v1/comentarios"

Write-Host ""
Write-Host "=============================================="
Write-Host "  PRUEBA 1: Inyeccion XSS"
Write-Host "=============================================="
curl.exe -k -s -X POST $BASE -H "Content-Type: application/json" -d '{\"puntuacion\": 5, \"texto\": \"<script>alert(hack)</script>\"}'
Write-Host ""

Write-Host ""
Write-Host "=============================================="
Write-Host "  PRUEBA 2: Rate Limiting (15 peticiones)"
Write-Host "=============================================="
for ($i=1; $i -le 15; $i++) {
    $status = curl.exe -k -s -o NUL -w "%{http_code}" -X POST $BASE -H "Content-Type: application/json" -d '{\"puntuacion\": 3, \"texto\": \"Prueba\"}'
    Write-Host "  Peticion $i -> HTTP $status"
}

Write-Host ""
Write-Host "=============================================="
Write-Host "  PRUEBA 3: Redireccion HTTP a HTTPS (301)"
Write-Host "=============================================="
curl.exe -s -o NUL -w "HTTP: %{http_code} Redirige a: %{redirect_url}" http://localhost

Write-Host ""
Write-Host "Pruebas completadas."