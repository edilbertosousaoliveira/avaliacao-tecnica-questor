CREATE OR REPLACE FUNCTION fn_get_clientes_sorteados()
RETURNS TABLE (
  id INT,
  nome VARCHAR,
  cpf VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    cl.id,
    cl.nome,
    cl.cpf
  FROM cliente cl
  INNER JOIN venda vd ON 
    vd.cliente_id = cl.id
  INNER JOIN venda_item vd_it ON
    vd_it.venda_id = vd.id
  INNER JOIN carro cr ON
    cr.id = vd_it.carro_id
  INNER JOIN carro_modelo cr_md ON 
    cr_md.id = cr.carro_modelo_id
  WHERE 
    cl.cpf LIKE '0%' AND
    cr.ano_lancamento = 2021 AND
    cr_md.descricao = 'Marea' AND
    cl.id NOT IN (
      SELECT
        vd_md_cl.cliente_id
      FROM fn_get_qtd_venda_modelo_cliente('Marea') vd_md_cl
      WHERE
        vd_md_cl.qtd_vendas > 1
    )
  ORDER BY 
    vd.data_hora
  LIMIT 15
  ;
END;
$$;