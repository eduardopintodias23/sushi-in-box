# Gera a página "Oferta do dia" do Grupo VIP: imagem + mensagem para hoje e os próximos dias.
# Roda sozinho no GitHub Actions todo dia; também roda no computador para testar:
#   .\whatsapp\gerar-ofertas.ps1                 (hoje + 6 dias, em .\site)
#   .\whatsapp\gerar-ofertas.ps1 -Dias 14 -Saida .\site-teste
param(
  [int]$Dias = 7,
  [string]$Saida = (Join-Path $PSScriptRoot '..\site'),
  [string]$Inicio = ''   # AAAA-MM-DD; vazio = hoje no horário de Brasília
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\automacao\arte.ps1')

$raiz = Resolve-Path (Join-Path $PSScriptRoot '..')
$cfg = Get-Content (Join-Path $PSScriptRoot 'ofertas.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$fotos = Join-Path $raiz 'fotos\leves'
New-Item -ItemType Directory -Force (Join-Path $Saida 'ofertas') | Out-Null
$Saida = (Resolve-Path $Saida).Path

# Brasil não tem horário de verão desde 2019: UTC-3 o ano todo.
$hoje = if ($Inicio) { [datetime]::ParseExact($Inicio, 'yyyy-MM-dd', $null) } else { [datetime]::UtcNow.AddHours(-3).Date }
$nomesDia = @('domingo', 'segunda', 'terca', 'quarta', 'quinta', 'sexta', 'sabado')
$rotulosDia = @('Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado')

function Format-Mensagem($o, $c) {
  $linhas = @(
    '🍣 *Oferta do dia — só pra quem tá no VIP*', '',
    $o.chamada, '',
    "📦 *$($o.produto)* — de ~$($o.preco_de)~ por *$($o.preco)*", '',
    "Use o cupom *$($c.cupom)* no site 👇", $c.link_pedido, '',
    "🛵 $($c.tele)", "⏰ $($c.validade)", '',
    $c.assinatura
  )
  if (-not $o.preco_de) { $linhas[4] = "📦 *$($o.produto)* por *$($o.preco)*" }
  if ($o.mensagem) { return [string]$o.mensagem }   # mensagem totalmente personalizada, se existir
  return ($linhas -join "`n")
}

$lista = @()
for ($d = 0; $d -lt $Dias; $d++) {
  $data = $hoje.AddDays($d)
  $chave = $data.ToString('yyyy-MM-dd')
  $especial = $cfg.datas.PSObject.Properties[$chave]
  $oferta = if ($especial) { $especial.Value } else { $cfg.semana.($nomesDia[[int]$data.DayOfWeek]) }
  $interacao = $cfg.interacoes[$data.DayOfYear % $cfg.interacoes.Count]

  $item = [ordered]@{
    data = $chave
    dia = $rotulosDia[[int]$data.DayOfWeek]
    fechado = ($null -eq $oferta)
  }
  if ($oferta) {
    $img = "ofertas/$chave.jpg"
    New-Arte -Slide $oferta.arte -Saida (Join-Path $Saida $img) -PastaFotos $fotos
    $item.nome = $oferta.nome
    $item.imagem = $img
    $item.mensagem = Format-Mensagem $oferta $cfg.config
    $item.interacao = $interacao
  }
  $lista += [pscustomobject]$item
  Write-Output ("{0} {1,-8} {2}" -f $chave, $item.dia, $(if ($oferta) { $oferta.nome } else { '(fechado)' }))
}

$dados = [ordered]@{ gerado_em = [datetime]::UtcNow.AddHours(-3).ToString('yyyy-MM-dd HH:mm'); dias = $lista }
$json = $dados | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText((Join-Path $Saida 'dados.json'), $json, (New-Object System.Text.UTF8Encoding $false))
Copy-Item (Join-Path $PSScriptRoot 'pagina\*') $Saida -Recurse -Force
Write-Output "Página gerada em $Saida"
