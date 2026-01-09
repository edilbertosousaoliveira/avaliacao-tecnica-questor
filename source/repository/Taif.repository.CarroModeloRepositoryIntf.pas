unit Taif.repository.CarroModeloRepositoryIntf;

interface

uses
  Taif.repository.RepositoryIntf, Taif.entity.CarroModelo;

type

  ICarroModeloRepository = interface(ICrudRepository<TCarroModelo>)
    ['{105D15DD-4EA4-47AF-888E-C765F2A33480}']
  end;

implementation

end.
