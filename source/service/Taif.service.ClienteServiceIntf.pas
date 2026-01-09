unit Taif.service.ClienteServiceIntf;

interface

uses
  System.Generics.Collections,
  Taif.entity.Cliente;

type

  IClienteService = interface(IInterface)
    ['{F247D394-EB27-4129-BA4A-2D442AAFAD03}']

    function InserirDadosBD(AQuantity: integer): integer;
    function ListOfLastAdded(AQuantity: integer): TList<TCliente>;
  end;

implementation

end.
