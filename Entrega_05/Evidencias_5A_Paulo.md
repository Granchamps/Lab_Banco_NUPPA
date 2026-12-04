# Evidências — Entrega 05A (Power BI + conexão Oracle)

**Aluno:** Paulo Gustavo Lisboa da Silva
**Data da execução:** 04/12/2026
**Ambiente:** Windows 11 · Power BI Desktop 2.159/2.160 · Oracle Database 21c XE (PDB `XEPDB1`)

---

## 1. Instalação do Oracle Client for Microsoft Tools (OCMT)

O conector Oracle do Power BI exige o **Oracle Client for Microsoft Tools (OCMT)**.
Instalado com sucesso:

| Item | Valor |
|---|---|
| Produto | Oracle Client for Microsoft Tools (64bit) |
| Versão | 19.32 |
| Pasta | `C:\Program Files\Oracle Client for Microsoft Tools` |
| Registro | `HKLM\SOFTWARE\Oracle\KEY_OracleClientForMicrosoftTools` |
| ODP.NET | `Oracle.ManagedDataAccess` presente no GAC |

> Durante a instalação, o assistente apresentou o erro `1152: Error extracting Setup.INI to the temporary location`.
> A causa era o diretório temporário do usuário; a instalação foi refeita apontando `TEMP`/`TMP` para
> `C:\Temp\ocmt` e concluída sem erros.

## 2. Configuração da fonte de dados no Power BI

Arquivo: `Entrega_05/Painel_NUPPA.pbix`

| Configuração | Valor |
|---|---|
| Fonte | `localhost:1521/xepdb1` |
| Tipo de credencial | Banco de dados (Oracle) |
| Usuário | `DW_NUPPA` |
| Nível de privacidade | Nenhum |

Caminho no Power BI: **Arquivo → Opções e configurações → Configurações da fonte de dados →
`localhost:1521/xepdb1` → Editar permissões → Banco de dados**.

> As credenciais ficam armazenadas no perfil do usuário do Windows. Em outra máquina, é preciso
> repetir esse passo (a senha não é gravada dentro do `.pbix`).

## 3. Teste de atualização (Refresh)

Após configurar as credenciais, o botão **Atualizar** foi executado e todas as consultas
concluíram com sucesso:

| Consulta | Resultado |
|---|---:|
| `MV_PRECOS_ANUAIS` | 158 linhas carregadas |
| `MV_PRECOS_MENSAIS` | 1.263 linhas carregadas |
| `VW_COTACOES_DETALHADAS` | 4.940 linhas carregadas |
| `VW_COTACOES_UNIFICADAS` | 4.940 linhas carregadas |
| `VW_DISPERSAO_PRECOS` | 4.940 linhas carregadas |
| `VW_PRECOS_MENSAIS` | 1.263 linhas carregadas |
| `VW_VARIACAO_BOLETINS` | 4.940 linhas carregadas |

As contagens coincidem exatamente com as validadas no banco (Entrega 04), confirmando que o
Power BI lê os objetos do esquema `DW_NUPPA` em `XEPDB1`.

## 4. Dashboard autoral — views materializadas (item 5A)

Para a entrega individual foi criado o arquivo **`Entrega_05/Painel_NUPPA_Paulo.pbix`**, derivado do
modelo do grupo (mesmas 7 tabelas do DW) e com uma página própria:

> **Dashboard Paulo (Views Materializadas)** — primeira página do arquivo

Visuais construídos **exclusivamente sobre as views materializadas**:

| Visual | Objeto | Campo |
|---|---|---|
| Cartão — Cotações analisadas | `MV_PRECOS_MENSAIS` | `Sum(QTD_COTACOES)` |
| Cartão — Preço médio (R$) | `MV_PRECOS_MENSAIS` | `Avg(PRECO_MEDIO_MES)` |
| Cartão — Menor preço (R$) | `MV_PRECOS_MENSAIS` | `Min(MENOR_PRECO_MES)` |
| Cartão — Maior preço (R$) | `MV_PRECOS_MENSAIS` | `Max(MAIOR_PRECO_MES)` |
| Linha — Preço médio mensal | `MV_PRECOS_MENSAIS` | `MES_LEVANTAMENTO` × `Avg(PRECO_MEDIO_MES)` |
| Coluna — Preço médio anual | `MV_PRECOS_ANUAIS` | `ANO` × `Avg(PRECO_MEDIO_ANO)` |
| Barras — Produtos com maior preço médio | `MV_PRECOS_MENSAIS` | `PRD_NOME` × `Avg(PRECO_MEDIO_MES)` |
| Tabela — Resumo anual | `MV_PRECOS_ANUAIS` | `ANO`, `Sum(QTD_COTACOES)`, `Avg/ Min/Max` de preço |

### Conferência visual × banco

Valores exibidos no painel e retornados pelo SQL (mesma sessão do refresh):

| Indicador | Painel | SQL (`DW_NUPPA`) |
|---|---:|---:|
| Cotações | 4,94 mil | `4940` |
| Preço médio | 60,50 | `60,5` |
| Menor preço | 1,00 | `1` |
| Maior preço | 724,00 | `724` |
| Linhas `MV_PRECOS_MENSAIS` | — | `1263` |
| Linhas `MV_PRECOS_ANUAIS` | — | `158` |

Resumo anual exibido na tabela do painel:

| Ano | Cotações | Preço médio | Menor | Maior |
|---|---:|---:|---:|---:|
| 2022 | 1.326 | 53,34 | 1,00 | 200,00 |
| 2023 | 273 | 50,05 | 3,00 | 140,00 |
| 2024 | 1.639 | 63,67 | 2,00 | 250,00 |
| 2025 | 1.702 | 65,52 | 2,00 | 724,00 |
| **Total** | **4.940** | **58,44** | **1,00** | **724,00** |

Evidências em imagem: `Evidencias_5A_Paulo_dashboard.png` (página completa) e
`Evidencias_5A_Paulo_tabela.png` (detalhe da tabela).

## 5. Resultado

- OCMT instalado e reconhecido pelo Power BI.
- Conexão Oracle autenticada com `DW_NUPPA`.
- Atualização completa sem erros (`ORA-`), com os 7 objetos carregados.
- Dashboard renderizado normalmente após o refresh (Boletins = 127, maior preço R$ 250,00,
  menor preço R$ 35,00).

**Observação:** antes da configuração, a atualização falhava com
`ORA-01017: senha/nome do usuário inválido; log-on negado`, pois a fonte estava usando
credenciais do Windows. O erro foi corrigido ao selecionar **Banco de dados** e informar
`DW_NUPPA` / senha.
