# Sushi In Box — automação de conteúdo

## Grupo VIP do WhatsApp: "Oferta do dia"

Todo dia às 17h (horário de Brasília) o GitHub gera sozinho a arte e a mensagem da oferta das 18h,
e publica na página "Oferta do dia". Às 18h, no celular: abrir a página → **Enviar no WhatsApp** →
escolher o Grupo VIP → enviar. Lá pelas 20h, a mesma coisa com a "Interação da noite".

### Mudar uma oferta
Tudo fica em [`whatsapp/ofertas.json`](whatsapp/ofertas.json):

- **`semana`** — a oferta de cada dia da semana (repete toda semana). Domingo = fechado.
  - `arte.foto`: número da foto (veja [`fotos/catalogo-fotos.md`](fotos/catalogo-fotos.md))
  - `arte.titulo`: a frase da arte (`\n` quebra a linha)
  - `preco` / `preco_de`: preço com desconto e preço normal
  - `chamada`: a primeira frase da mensagem
- **`datas`** — ofertas especiais que substituem um dia específico. Exemplo:
  ```json
  "datas": {
    "2026-12-24": {
      "nome": "Véspera de Natal",
      "arte": { "foto": "2.0-3", "modo": "faixa", "rotulo": "Encomendas de Natal", "titulo": "Natal com\nSelect 3.", "preco": "R$ 169,90" },
      "chamada": "Natal sem cozinhar? A gente resolve.",
      "produto": "Select 3", "preco": "R$ 169,90"
    }
  }
  ```
- **`interacoes`** — as mensagens da noite (enquete, bastidor, lembrete). Elas se revezam sozinhas.
- **`config`** — link de pedido, cupom, texto da tele e assinatura.

Depois de salvar a mudança no GitHub, a página se atualiza sozinha em 1–2 minutos.

### Arquivos
| Pasta | O que tem |
|---|---|
| `whatsapp/` | ofertas, gerador da página e a página em si |
| `automacao/arte.ps1` | o desenho das artes (preto + laranja, foto real, uma frase) |
| `automacao/gerar-carrossel.ps1` | gera carrosséis do Instagram a partir de um JSON |
| `fotos/leves/` | as 73 fotos em tamanho leve |
| `.github/workflows/` | o agendamento diário |

### Testar no computador
```powershell
.\whatsapp\gerar-ofertas.ps1 -Saida .\site
```
