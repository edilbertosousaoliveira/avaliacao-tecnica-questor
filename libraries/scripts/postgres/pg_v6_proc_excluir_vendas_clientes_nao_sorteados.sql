CREATE OR REPLACE PROCEDURE public.proc_excluir_vendas_clientes_nao_sorteados()
LANGUAGE plpgsql
AS $$
DECLARE 
  v_venda_id INT;
BEGIN
  FOR v_venda_id in (
    SELECT
      vnd.id
    FROM venda vnd
    WHERE
      NOT EXISTS(
        SELECT 1
		FROM fn_get_clientes_sorteados() fn_cl_srt
		WHERE
		  fn_cl_srt.id = vnd.cliente_id
      )
  )
  LOOP
	DELETE FROM venda_item 
	WHERE
	  venda_id = v_venda_id
	;
	DELETE FROM venda 
	WHERE
	  id = v_venda_id
	;
  END LOOP;
END;
$$
;