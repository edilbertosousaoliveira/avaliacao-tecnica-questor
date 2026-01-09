unit Taif.repository.ClienteRepository;

interface

uses
  Taif.repository.AbstractRepository, Taif.entity.Cliente,
  Taif.repository.ClienteRepositoryIntf;

type

  TClienteRepository = class(TAbstractRepository<TCliente>, IClienteRepository)
  end;

implementation

initialization
  Container.RegisterType<IClienteRepository, TClienteRepository>;

end.
