unit Taif.service.VendaItemService;

interface

uses
  Taif.service.AbstractService, Taif.entity.Venda,
  Taif.repository.VendaItemRepositoryIntf, Taif.service.VendaItemServiceIntf;

type

  TVendaItemService = class(TAbstractService<TVendaItem, IVendaItemRepository>,
    IVendaItemService)
  end;

implementation

initialization
  Container.RegisterType<IVendaItemService, TVendaItemService>;

end.


