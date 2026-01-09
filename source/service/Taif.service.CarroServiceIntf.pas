unit Taif.service.CarroServiceIntf;

interface

uses
  System.Generics.Collections,
  Taif.entity.Carro;

type

  ICarroService = interface(IInterface)
    ['{9A4E061D-A8B2-4A15-B67D-E6A21CC3CCD1}']

    function InserirDadosBD(AQuantity: integer): integer;
    function RandomList(AQuantity: integer): TList<TCarro>;
  end;

implementation

end.
