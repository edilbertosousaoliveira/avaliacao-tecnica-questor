unit Taif.repository.CarroModeloRepository;

interface

uses
  Taif.repository.AbstractRepository, Taif.entity.CarroModelo,
  Taif.repository.CarroModeloRepositoryIntf;

type

  TCarroModeloRepository = class(TAbstractRepository<TCarroModelo>,
    ICarroModeloRepository)
  end;

implementation

initialization
  Container.RegisterType<ICarroModeloRepository, TCarroModeloRepository>;

end.
