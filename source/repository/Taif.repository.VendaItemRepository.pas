unit Taif.repository.VendaItemRepository;

interface

uses
  Taif.repository.AbstractRepository, Taif.entity.Venda,
  Taif.repository.VendaItemRepositoryIntf;

type

  TVendaItemRepository = class(TAbstractRepository<TVendaItem>,
    IVendaItemRepository)
  end;

implementation

initialization
  Container.RegisterType<IVendaItemRepository, TVendaItemRepository>;

end.
