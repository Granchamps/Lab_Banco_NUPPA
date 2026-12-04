# Evidências — Entrega 04 (Data Warehouse NUPPA)

**Aluno:** Paulo Gustavo Lisboa da Silva
**Data da execução:** 04/12/2026
**Ambiente:** Oracle Database 21c Express Edition — PDB `XEPDB1`
**Usuário:** `DW_NUPPA` / `dwnuppasenha`
**Script reproduzível:** `Entrega_04/05.Execucao_Paulo.sql`

---

## 1. Objetos criados

| Tipo | Objeto | Situação |
|---|---|---|
| View dinâmica | `VW_COTACOES_UNIFICADAS` | Criada |
| View dinâmica | `VW_COTACOES_DETALHADAS` | Criada |
| View dinâmica | `VW_PRECOS_MENSAIS` | Criada |
| View dinâmica | `VW_VARIACAO_BOLETINS` | Criada |
| View dinâmica | `VW_DISPERSAO_PRECOS` | Criada |
| View materializada | `MV_PRECOS_MENSAIS` | Criada e atualizada (`COMPLETE`) |
| View materializada | `MV_PRECOS_ANUAIS` | Criada e atualizada (`COMPLETE`) |

### Contagem de registros

| Objeto | Registros |
|---|---:|
| `VW_COTACOES_UNIFICADAS` | 4.940 |
| `VW_COTACOES_DETALHADAS` | 4.940 |
| `VW_PRECOS_MENSAIS` | 1.263 |
| `VW_VARIACAO_BOLETINS` | 4.940 |
| `VW_DISPERSAO_PRECOS` | 4.940 |
| `MV_PRECOS_MENSAIS` | 1.263 |
| `MV_PRECOS_ANUAIS` | 158 |

### Última atualização das views materializadas

| MV | Staleness | Refresh | Data/hora |
|---|---|---|---|
| `MV_PRECOS_MENSAIS` | FRESH / VALID | COMPLETE | 04/12/2026 18:24:18 |
| `MV_PRECOS_ANUAIS` | FRESH / VALID | COMPLETE | 04/12/2026 18:24:22 |

---

## 2. Consultas analíticas (item 4D)

### Q1 — Cotações por ano

| BLT_ANO | Boletins | Cotações | Cotações com preço médio |
|---:|---:|---:|---:|
| 2022 | 35 | 1.326 | 1.088 |
| 2023 | 7 | 273 | 236 |
| 2024 | 41 | 1.639 | 1.511 |
| 2025 | 44 | 1.702 | 1.579 |

### Q2 — Produtos cotados por boletim (5 mais recentes)

| Data do levantamento | Ano | Boletim | Produtos cotados | Com preço médio |
|---|---:|---:|---:|---:|
| 31/10/2025 | 2025 | 128 | 35 | 35 |
| 24/10/2025 | 2025 | 127 | 37 | 33 |
| 17/10/2025 | 2025 | 126 | 32 | 32 |
| 10/10/2025 | 2025 | 125 | 40 | 36 |
| 03/10/2025 | 2025 | 124 | 35 | 34 |

### Q3 — Cotações por categoria

| Categoria | Apresentações | Cotações |
|---|---:|---:|
| Folhosas | 12 | 1.508 |
| Frutos | 11 | 1.348 |
| Raízes Tuberosas | 5 | 614 |
| Frutas | 5 | 583 |
| Flores | 3 | 381 |
| Temperos | 3 | 379 |
| Leguminosas (vagens) | 1 | 127 |

### Q4 — Preço médio mensal (`MV_PRECOS_MENSAIS`, amostra)

| Mês | Produto | Variedade | Apresentação | Unidade | Qtde. cotações | Preço médio |
|---|---|---|---|---:|---:|---:|
| 01/10/2025 | Abobrinha | Italiana | caixa | kg | 5 | 41,33 |
| 01/10/2025 | Abóbora | Cabotiá | caixa | kg | 5 | 95,00 |
| 01/10/2025 | Acelga | — | dúzia | — | 5 | 53,86 |
| 01/10/2025 | Agrião | — | dúzia | — | 5 | 78,30 |
| 01/10/2025 | Alface | Americana | dúzia | — | 3 | 40,37 |

### Q5 — Maiores variações percentuais entre boletins (amostra)

| Data | Produto | Variedade | Preço médio | Preço anterior | Variação % |
|---|---|---|---:|---:|---:|
| 31/10/2025 | Couve | Manteiga | 36,00 | 22,67 | 58,80 |
| 31/10/2025 | Alface | Americana | 49,50 | 35,60 | 39,04 |
| 31/10/2025 | Alface | Crespa | 32,50 | 26,00 | 25,00 |
| 31/10/2025 | Berinjela | Japonesa | 100,00 | 82,50 | 21,21 |
| 31/10/2025 | Espinafre | — | 72,00 | 60,00 | 20,00 |

### Q6 — Maiores amplitudes de preço (amostra)

| Data | Produto | Variedade | Preço mín. | Preço máx. | Amplitude % |
|---|---|---|---:|---:|---:|
| 24/11/2022 | Salsinha | — | 1,00 | 30,00 | 2.900,00 |
| 01/08/2025 | Alface | Crespa | 20,00 | 524,00 | 2.520,00 |
| 28/03/2025 | Couve | Manteiga | 36,00 | 724,00 | 1.911,11 |
| 15/12/2022 | Salsinha | — | 1,50 | 30,00 | 1.900,00 |
| 24/11/2022 | Coentro | — | 1,00 | 15,00 | 1.400,00 |

---

## 3. Como reproduzir

No SQL Developer, conectado como `DW_NUPPA` em `localhost:1521/XEPDB1`:

1. Abra `Entrega_04/05.Execucao_Paulo.sql`.
2. Execute como **Script** (`F5`).
3. O script recria as views, recria/atualiza as views materializadas, valida as contagens e executa as seis consultas de `04.Consultas_Paulo.sql`.

> Resultado da execução completa: **nenhum erro `ORA-`**. As consultas de validação/analíticas retornaram linhas (7 na validação; 4, 127, 7, 1.263, 4.218 e 4.560 nas seis consultas analíticas).
