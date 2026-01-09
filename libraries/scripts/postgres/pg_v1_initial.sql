CREATE TABLE IF NOT EXISTS public.cliente (
  id SERIAL NOT NULL,
  nome VARCHAR(100) NOT NULL,
  cpf VARCHAR(11) NOT NULL,
  CONSTRAINT pk_cliente PRIMARY KEY(id)
);

CREATE TABLE IF NOT EXISTS public.carro_modelo (
  id SERIAL NOT NULL,
  descricao VARCHAR(50) NOT NULL,
  CONSTRAINT pk_carro_modelo PRIMARY KEY(id),
  CONSTRAINT uq_carro_modelo_descricao UNIQUE (descricao)
);

CREATE TABLE IF NOT EXISTS public.carro (
  id SERIAL NOT NULL,
  nome VARCHAR(100) NOT NULL,
  carro_modelo_id INTEGER NOT NULL,
  ano_lancamento integer NOT NULL,
  CONSTRAINT pk_modelo_carro PRIMARY KEY(id),
  CONSTRAINT fk_carro_carro_modelo FOREIGN KEY (carro_modelo_id) REFERENCES carro_modelo(id),
  CONSTRAINT uq_carro_modelo_ano UNIQUE (carro_modelo_id, ano_lancamento)
);

CREATE TABLE IF NOT EXISTS public.venda (
  id SERIAL NOT NULL,
  cliente_id INTEGER NOT NULL,
  data_hora TIMESTAMP NOT NULL,
  CONSTRAINT pk_venda PRIMARY KEY(id),
  CONSTRAINT fk_venda_cliente FOREIGN KEY (cliente_id) REFERENCES cliente (id)
);

CREATE TABLE IF NOT EXISTS public.venda_item (
  id SERIAL NOT NULL,
  venda_id INTEGER NOT NULL,
  carro_id INTEGER NOT NULL,
  CONSTRAINT pk_venda_item PRIMARY KEY(id),
  CONSTRAINT fk_venda_item_venda FOREIGN KEY (venda_id) REFERENCES venda (id),
  CONSTRAINT fk_venda_item_carro FOREIGN KEY (carro_id) REFERENCES carro (id)
);