unit Taif.repository.CarroRepository;

interface

uses
  Taif.repository.AbstractRepository, Taif.entity.Carro,
  Taif.repository.CarroRepositoryIntf;

type

  TCarroRepository = class(TAbstractRepository<TCarro>, ICarroRepository)
  end;

implementation

initialization
  Container.RegisterType<ICarroRepository, TCarroRepository>;

end.
