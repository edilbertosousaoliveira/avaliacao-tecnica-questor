CREATE OR REPLACE FUNCTION fn_get_qtd_venda_modelo(p_carro_modelo_descricao VARCHAR)
RETURNS TABLE (
  qtd_vendas BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    COUNT(DISTINCT vd.id)
  FROM venda vd
  INNER JOIN venda_item vd_it ON
    vd_it.venda_id = vd.id
  INNER JOIN carro cr ON
    cr.id = vd_it.carro_id
  INNER JOIN carro_modelo cr_md ON 
    cr_md.id = cr.carro_modelo_id
  WHERE 
    LOWER(cr_md.descricao) = LOWER(p_carro_modelo_descricao);
END;
$$;