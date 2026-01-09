unit Taif.repository.VendaRepository;

interface

uses
  System.Generics.Collections,
  Taif.repository.AbstractRepository, Taif.entity.Venda,
  Taif.repository.VendaRepositoryIntf, Taif.dto.ClienteQtdVendasDto;

type

  TVendaRepository = class(TAbstractRepository<TVenda>, IVendaRepository)
  public
    function QuantidadeVendaModelo(ACarroModeloDescricao: string): integer;

    function QuantidadeVendaModeloPorCliente(
      ACarroModeloDescricao: string): TList<TClienteQtdVendasDto>;

    function QuantidadeClientesSemVenda: integer;
    procedure DeleteVendasClientesNaoSorteados;
  end;

implementation

uses
  Data.DB, System.SysUtils;

{ TVendaRepository }

procedure TVendaRepository.DeleteVendasClientesNaoSorteados;
begin
  ExecSQL(
    'CALL proc_excluir_vendas_clientes_nao_sorteados();',
    [], []
  );
end;

function TVendaRepository.QuantidadeClientesSemVenda: integer;
begin
  Result := ExecSQLScalar(
    'select qtd_clientes from fn_get_qtd_cliente_sem_venda()',
    [], []
  );
end;

function TVendaRepository.QuantidadeVendaModelo(
  ACarroModeloDescricao: string): integer;
begin
  Result := ExecSQLScalar(
    'select qtd_vendas from fn_get_qtd_venda_modelo(:p_carro_modelo_descricao)',
    [ACarroModeloDescricao],
    []
  );
end;

function TVendaRepository.QuantidadeVendaModeloPorCliente(
  ACarroModeloDescricao: string): TList<TClienteQtdVendasDto>;
var
  vDataSet: TDataSet;
  vClienteQtdVendas: TClienteQtdVendasDto;
begin
  Result := TList<TClienteQtdVendasDto>.Create;
  try
    vDataSet := OpenSQL(
      'select '+
      '  cliente_id, cliente_nome, qtd_vendas '+
      'from fn_get_qtd_venda_modelo_cliente(:p_carro_modelo_descricao)',
      [ACarroModeloDescricao],
      []
    );
    try
      while not vDataSet.Eof do
      begin
        vClienteQtdVendas := TClienteQtdVendasDto.Create;
        EntityManager.Attach(vClienteQtdVendas);

        vClienteQtdVendas.ClienteId := vDataSet.FieldByName('cliente_id').AsInteger;
        vClienteQtdVendas.ClienteNome := vDataSet.FieldByName('cliente_nome').AsString;
        vClienteQtdVendas.QtdVendas := vDataSet.FieldByName('qtd_vendas').AsInteger;
        Result.Add(vClienteQtdVendas);

        vDataSet.Next;
      end;
    finally
      FreeAndNil(vDataSet);
    end;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

initialization
  Container.RegisterType<IVendaRepository, TVendaRepository>;

end.
