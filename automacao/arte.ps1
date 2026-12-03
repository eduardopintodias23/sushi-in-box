# Módulo de arte da Sushi In Box: desenha uma imagem 1080x1350 (4:5) a partir de uma foto real
# e de textos curtos, seguindo a identidade (preto + laranja, uma frase, preço em destaque).
# Uso: . .\arte.ps1 ; New-Arte -Slide $obj -Saida 'x.jpg' -PastaFotos '..\fotos\leves'
#
# Campos do $Slide: foto (ex. "3.0-13"), modo ("cheio" | "faixa"), foco_x, foco_y (0..1),
#                   rotulo, titulo (use \n para quebrar linha), preco, preco_de (preço riscado), arraste (bool)
Add-Type -AssemblyName System.Drawing

$script:W = 1080; $script:H = 1350; $script:M = 80
$script:Preto   = [System.Drawing.Color]::FromArgb(18, 17, 16)
$script:Laranja = [System.Drawing.Color]::FromArgb(236, 106, 32)
$script:Branco  = [System.Drawing.Color]::FromArgb(248, 244, 238)

function script:New-Fonte($familia, $tamanho) {
  New-Object System.Drawing.Font $familia, $tamanho, ([System.Drawing.FontStyle]::Regular), ([System.Drawing.GraphicsUnit]::Pixel)
}
function script:Get-FamiliaTitulo {
  $instaladas = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
  foreach ($f in 'Poppins ExtraBold', 'Poppins', 'Segoe UI Black', 'Arial Black') { if ($instaladas -contains $f) { return $f } }
  return 'Arial'
}
function script:Get-FamiliaTexto {
  $instaladas = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
  foreach ($f in 'Poppins SemiBold', 'Segoe UI Semibold', 'Arial') { if ($instaladas -contains $f) { return $f } }
  return 'Arial'
}

function script:Write-Texto($g, $texto, $fonte, $cor, $x, $y, $larg) {
  $fmt = New-Object System.Drawing.StringFormat
  $tam = $g.MeasureString($texto, $fonte, [int]$larg, $fmt)
  $sombra = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 0, 0, 0))
  $g.DrawString($texto, $fonte, $sombra, (New-Object System.Drawing.RectangleF ($x + 2), ($y + 3), $larg, ($tam.Height + 10)), $fmt)
  $g.DrawString($texto, $fonte, (New-Object System.Drawing.SolidBrush $cor), (New-Object System.Drawing.RectangleF $x, $y, $larg, ($tam.Height + 10)), $fmt)
  return $tam.Height
}

function script:Write-Pilula($g, $texto, $fonte, $x, $y) {
  $s = $g.MeasureString($texto, $fonte)
  $pw = $s.Width + 48; $ph = $s.Height + 12
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc($x, $y, $ph, $ph, 90, 180); $path.AddArc($x + $pw - $ph, $y, $ph, $ph, 270, 180); $path.CloseFigure()
  $g.FillPath((New-Object System.Drawing.SolidBrush $script:Laranja), $path)
  $g.DrawString($texto, $fonte, (New-Object System.Drawing.SolidBrush $script:Preto), ($x + 24), ($y + 6))
  return @{ W = $pw; H = $ph }
}

function New-Arte {
  param([Parameter(Mandatory)]$Slide, [Parameter(Mandatory)][string]$Saida, [Parameter(Mandatory)][string]$PastaFotos)
  $W = $script:W; $H = $script:H; $M = $script:M
  $famT = Get-FamiliaTitulo; $famX = Get-FamiliaTexto
  $fTitulo = New-Fonte $famT 84; $fPreco = New-Fonte $famT 64
  $fRotulo = New-Fonte $famX 30; $fRodape = New-Fonte $famX 26; $fDe = New-Fonte $famX 36

  $bmp = New-Object System.Drawing.Bitmap $W, $H
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.Clear($script:Preto)

  $arquivo = Join-Path $PastaFotos "sushi-$($Slide.foto).jpg"
  if (-not (Test-Path $arquivo)) { throw "Foto não encontrada: $arquivo" }
  $img = [System.Drawing.Image]::FromFile((Resolve-Path $arquivo))
  $fx = if ($null -ne $Slide.foco_x) { [double]$Slide.foco_x } else { 0.5 }
  $fy = if ($null -ne $Slide.foco_y) { [double]$Slide.foco_y } else { 0.5 }
  $titulo = if ($Slide.titulo) { ([string]$Slide.titulo).Replace('\n', "`n") } else { $null }

  if ($Slide.modo -eq 'faixa') {
    $ph = [int]($W * $img.Height / $img.Width)
    $py = $H - $ph - 150
    $g.DrawImage($img, 0, $py, $W, $ph)
    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.Rectangle 0, ($py - 1), $W, 140), $script:Preto, ([System.Drawing.Color]::FromArgb(0, 18, 17, 16)), 90
    $g.FillRectangle($grad, 0, $py - 1, $W, 140)
    $y = 170
  } else {
    $escala = [Math]::Max($W / $img.Width, $H / $img.Height)
    $sw = $W / $escala; $sh = $H / $escala
    $sx = [Math]::Min([Math]::Max($img.Width * $fx - $sw / 2, 0), $img.Width - $sw)
    $sy = [Math]::Min([Math]::Max($img.Height * $fy - $sh / 2, 0), $img.Height - $sh)
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, $W, $H), (New-Object System.Drawing.Rectangle ([int]$sx), ([int]$sy), ([int]$sw), ([int]$sh)), [System.Drawing.GraphicsUnit]::Pixel)
    $gh = 760
    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.Rectangle 0, ($H - $gh), $W, $gh), ([System.Drawing.Color]::FromArgb(0, 18, 17, 16)), ([System.Drawing.Color]::FromArgb(235, 18, 17, 16)), 90
    $g.FillRectangle($grad, 0, $H - $gh, $W, $gh)
    $bloco = 0
    if ($Slide.rotulo) { $bloco += 50 }
    if ($titulo) { $bloco += $g.MeasureString($titulo, $fTitulo, ($W - 2 * $M)).Height }
    if ($Slide.preco) { $bloco += 110 }
    $y = $H - 150 - $bloco
  }
  $img.Dispose()

  if ($Slide.rotulo) { [void](Write-Texto $g ([string]$Slide.rotulo).ToUpper() $fRotulo $script:Laranja $M $y ($W - 2 * $M)); $y += 50 }
  if ($titulo) { $y += Write-Texto $g $titulo $fTitulo $script:Branco $M $y ($W - 2 * $M) }
  if ($Slide.preco) {
    $y += 20
    $p = Write-Pilula $g $Slide.preco $fPreco $M $y
    if ($Slide.preco_de) {
      $de = "de $($Slide.preco_de)"
      $dx = $M + $p.W + 28; $dy = $y + ($p.H - 44) / 2
      $g.DrawString($de, $fDe, (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(210, 248, 244, 238))), $dx, $dy)
      $dw = $g.MeasureString($de, $fDe).Width
      $g.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(230, 236, 106, 32)), 4), ($dx + 50), ($dy + 26), ($dx + $dw - 8), ($dy + 26))
    }
  }

  $g.DrawString('@sushiinboxx', $fRodape, (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 248, 244, 238))), $M, $H - 80)
  $ass = 'Pense fora da caixa.'
  $aw = $g.MeasureString($ass, $fRodape).Width
  $g.DrawString($ass, $fRodape, (New-Object System.Drawing.SolidBrush $script:Laranja), $W - $M - $aw, $H - 80)
  if ($Slide.arraste) {
    $t = 'arraste  ' + [char]0x2192
    $tw = $g.MeasureString($t, $fRodape).Width
    $g.DrawString($t, $fRodape, (New-Object System.Drawing.SolidBrush $script:Branco), $W - $M - $tw, 70)
  }
  $g.Dispose()

  $enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
  $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 90L
  New-Item -ItemType Directory -Force (Split-Path $Saida) | Out-Null
  $bmp.Save($Saida, $enc, $ep); $bmp.Dispose()
}
