unit Taif.repository.SorteioRepositoryIntf;

interface

uses
  System.Generics.Collections,
  Taif.entity.Cliente;

type

  ISorteioRepository = interface(IInterface)
    ['{A16D4E90-7F90-4D06-B682-4AB101CB9CA2}']
    function ClientesSorteados: TList<TCliente>;
  end;

implementation

end.
