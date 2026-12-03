# Gera os slides de um carrossel (1080x1350, 4:5) a partir de um arquivo JSON.
# Uso: .\automacao\gerar-carrossel.ps1 -Config .\posts\2026-12-08-terca-combo-campeao\carrossel.json
param([Parameter(Mandatory)][string]$Config, [string]$PastaFotos = (Join-Path $PSScriptRoot '..\fotos\leves'))
. (Join-Path $PSScriptRoot 'arte.ps1')

$cfg = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json
$saida = Join-Path (Split-Path (Resolve-Path $Config)) 'slides'
$i = 0
foreach ($s in $cfg.slides) {
  $i++
  New-Arte -Slide $s -Saida (Join-Path $saida ("slide-{0:D2}.jpg" -f $i)) -PastaFotos $PastaFotos
}
"Slides gerados: $i em $saida"
