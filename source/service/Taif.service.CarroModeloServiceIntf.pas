unit Taif.service.CarroModeloServiceIntf;

interface

uses
  Taif.entity.CarroModelo, Taif.service.ServiceIntf;

type

  ICarroModeloService = interface(ICrudService<TCarroModelo>)
    ['{0F947366-BF9B-48CF-A875-5B92A506C078}']

    function FindByDescricao(ADescricao: string): TCarroModelo;
  end;

implementation

end.
