unit Taif.service.VendaServiceIntf;

interface

uses
  System.Generics.Collections,
  Taif.service.ServiceIntf, Taif.entity.Venda, Taif.dto.ClienteQtdVendasDto;

type

  IVendaService = interface(ICrudService<TVenda>)
    ['{D792071B-F3CD-414C-A6BD-0B6498555F90}']

    function InserirDadosBD: integer;
    function QuantidadeVendaModelo(ACarroModeloDescricao: string): integer;

    function QuantidadeVendaModeloPorCliente(
      ACarroModeloDescricao: string): TList<TClienteQtdVendasDto>;

    function QuantidadeClientesSemVenda: integer;
    procedure DeleteVendasClientesNaoSorteados;
  end;

implementation

end.
