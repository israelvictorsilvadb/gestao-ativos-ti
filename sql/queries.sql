SELECT *
FROM vw_emprestimos_ativos
ORDER BY situacao_prazo ASC, data_prevista_devolucao ASC;


SELECT *
FROM vw_inventario_resumo
ORDER BY valor_total_investido DESC;


SELECT
    d.centro_custo,
    d.nome_departamento,
    COUNT(e.id_emprestimo) AS qtd_ativos_alocados,
    ROUND(COALESCE(SUM(a.valor_aquisicao), 0), 2) AS valor_patrimonial_em_uso
FROM departamentos d
LEFT JOIN colaboradores col ON d.id_departamento = col.id_departamento
LEFT JOIN emprestimos e ON col.id_colaborador = e.id_colaborador
    AND e.data_devolucao_real IS NULL
LEFT JOIN ativos a ON e.id_ativo = a.id_ativo
GROUP BY d.id_departamento, d.centro_custo, d.nome_departamento
ORDER BY valor_patrimonial_em_uso DESC;


SELECT
    a.codigo_patrimonio,
    a.marca || ' ' || a.modelo AS equipamento,
    col.matricula,
    col.nome_completo AS colaborador,
    d.nome_departamento,
    e.data_emprestimo,
    e.data_prevista_devolucao,
    COALESCE(e.data_devolucao_real, 'EM POSSE ATUAL') AS data_devolucao,
    e.observacoes
FROM emprestimos e
JOIN ativos a ON e.id_ativo = a.id_ativo
JOIN colaboradores col ON e.id_colaborador = col.id_colaborador
JOIN departamentos d ON col.id_departamento = d.id_departamento
WHERE a.codigo_patrimonio = 'PAT-001'
ORDER BY e.data_emprestimo DESC;


SELECT
    a.codigo_patrimonio,
    a.marca,
    a.modelo,
    c.nome_categoria,
    a.data_aquisicao,
    date(a.data_aquisicao, '+' || c.vida_util_meses || ' months') AS fim_vida_util_previsto,
    a.status,
    CASE
        WHEN date('now') >= date(a.data_aquisicao, '+' || c.vida_util_meses || ' months')
            THEN 'VIDA UTIL EXCEDIDA'
        ELSE 'DENTRO DO CICLO'
    END AS status_ciclo_vida
FROM ativos a
JOIN categorias_ativo c ON a.id_categoria = c.id_categoria
WHERE a.status != 'BAIXADO'
ORDER BY fim_vida_util_previsto ASC;