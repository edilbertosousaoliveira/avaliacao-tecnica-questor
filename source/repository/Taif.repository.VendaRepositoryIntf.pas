unit Taif.repository.VendaRepositoryIntf;

interface

uses
  System.Generics.Collections,
  Taif.repository.RepositoryIntf, Taif.entity.Venda,
  Taif.dto.ClienteQtdVendasDto;

type

  IVendaRepository = interface(ICrudRepository<TVenda>)
    ['{F7AFBA07-F54F-43B0-AE31-5506EC4BA19D}']

    function QuantidadeVendaModelo(ACarroModeloDescricao: string): integer;

    function QuantidadeVendaModeloPorCliente(
      ACarroModeloDescricao: string): TList<TClienteQtdVendasDto>;

    function QuantidadeClientesSemVenda: integer;
    procedure DeleteVendasClientesNaoSorteados;
  end;

implementation

end.
