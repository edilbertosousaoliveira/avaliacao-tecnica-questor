unit Taif.repository.VendaItemRepositoryIntf;

interface

uses
  Taif.repository.RepositoryIntf, Taif.entity.Venda;

type

  IVendaItemRepository = interface(ICrudRepository<TVendaItem>)
    ['{AC974F4C-527F-4914-A186-BA4ADC609B7D}']
  end;

implementation

end.
