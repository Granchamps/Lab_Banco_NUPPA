-- Consultas estratégicas no Banco de Dados NUPPA
-- Paulo Gustavo Lisboa da Silva
--
-- Observação: SET SQLBLANKLINES ON permite executar o arquivo no SQL*Plus
-- (que, por padrão, encerra o comando em linhas em branco).

SET SQLBLANKLINES ON

-- Preço médio do produto no boletim anterior

SELECT
    p.prd_nome,
    b.blt_num,
    b.blt_ano,
    b.blt_data_lev,
    co.cot_prc_med,

    LAG(co.cot_prc_med) OVER (
        PARTITION BY p.prd_id
        ORDER BY b.blt_data_lev
    ) preco_anterior,

    co.cot_prc_med -
    LAG(co.cot_prc_med) OVER (
        PARTITION BY p.prd_id
        ORDER BY b.blt_data_lev
    ) variacao_preco

FROM cotacao co
JOIN boletim b
    ON b.blt_id = co.cot_blt_id
JOIN produto_apresentacao pa
    ON pa.pap_id = co.cot_pap_id
JOIN produto p
    ON p.prd_id = pa.pap_prd_id

ORDER BY
    p.prd_nome,
    b.blt_data_lev;

-- Período em que cada produto apresentou a maior alta
-- (a variação é calculada em uma subconsulta porque o Oracle não permite
--  aninhar LAG dentro do ORDER BY de outra função analítica)

SELECT
    prd_nome,
    blt_data_lev,
    cot_prc_med,
    variacao
FROM (
    SELECT
        prd_id,
        prd_nome,
        blt_data_lev,
        cot_prc_med,
        variacao,
        RANK() OVER (
            PARTITION BY prd_id
            ORDER BY variacao DESC NULLS LAST
        ) ranking
    FROM (
        SELECT
            p.prd_id,
            p.prd_nome,
            b.blt_data_lev,
            co.cot_prc_med,

            co.cot_prc_med -
            LAG(co.cot_prc_med) OVER (
                PARTITION BY p.prd_id
                ORDER BY b.blt_data_lev
            ) variacao

        FROM cotacao co
        JOIN boletim b
            ON b.blt_id = co.cot_blt_id
        JOIN produto_apresentacao pa
            ON pa.pap_id = co.cot_pap_id
        JOIN produto p
            ON p.prd_id = pa.pap_prd_id
    )
)
WHERE ranking = 1
ORDER BY prd_nome;

-- Top 3 produtos mais caros por grupo alimentar

SELECT *
FROM (
    SELECT
        g.grp_nome,
        p.prd_nome,
        co.cot_prc_med,

        DENSE_RANK() OVER (
            PARTITION BY g.grp_id
            ORDER BY co.cot_prc_med DESC
        ) posicao

    FROM cotacao co
    JOIN produto_apresentacao pa
        ON pa.pap_id = co.cot_pap_id
    JOIN produto p
        ON p.prd_id = pa.pap_prd_id
    JOIN categoria c
        ON c.cat_id = p.prd_cat_id
    JOIN grupo_alimentar g
        ON g.grp_id = c.cat_grp_id
)
WHERE posicao <= 3

ORDER BY
    grp_nome,
    posicao;
