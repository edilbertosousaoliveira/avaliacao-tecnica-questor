unit Taif.service.VendaItemServiceIntf;

interface

uses
  Taif.service.ServiceIntf, Taif.entity.Venda;

type

  IVendaItemService = interface(ICrudService<TVendaItem>)
    ['{8CEB2BB5-F75D-4748-9ACB-D8FA0D23F7EC}']
  end;

implementation

end.
