unit Taif.service.SorteioServiceIntf;

interface

uses
  System.Generics.Collections,
  Taif.entity.Cliente;

type

  ISorteioService = interface(IInterface)
    ['{62B7D2B5-2D3D-478B-85AB-EA9F98B177E1}']

    function ClientesSorteados: TList<TCliente>;
  end;

implementation

end.
