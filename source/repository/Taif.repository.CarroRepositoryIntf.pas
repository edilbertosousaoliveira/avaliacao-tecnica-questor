unit Taif.repository.CarroRepositoryIntf;

interface

uses
  Taif.repository.RepositoryIntf, Taif.entity.Carro;

type

  ICarroRepository = interface(ICrudRepository<TCarro>)
    ['{311CE8F4-C751-4D9A-B097-9B9293E45C8E}']
  end;

implementation

end.
