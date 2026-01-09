CREATE OR REPLACE FUNCTION fn_get_qtd_cliente_sem_venda()
RETURNS TABLE (
  qtd_clientes BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    COUNT(DISTINCT cl.id)
  FROM cliente cl
  LEFT JOIN venda vd ON 
    vd.cliente_id = cl.id
  WHERE 
    vd.id IS NULL;
END;
$$;