unit Taif.repository.ClienteRepositoryIntf;

interface

uses
  Taif.repository.RepositoryIntf, Taif.entity.Cliente;

type

  IClienteRepository = interface(ICrudRepository<TCliente>)
    ['{51954209-32A6-46E8-985F-AF46B0D07BD2}']
  end;

implementation

end.
