unit Taif.service.ClienteService;

interface

uses
  System.Generics.Collections,
  Taif.service.AbstractService, Taif.entity.Cliente,
  Taif.repository.ClienteRepositoryIntf, Taif.service.ClienteServiceIntf;

type

  TClienteService = class(TAbstractService<TCliente, IClienteRepository>,
    IClienteService)
  public
    function InserirDadosBD(AQuantity: integer): integer;
    function ListOfLastAdded(AQuantity: integer): TList<TCliente>;
  end;

implementation

uses
  System.SysUtils,
  Taif.util.Generators;

{ TClienteService }

function TClienteService.InserirDadosBD(AQuantity: integer): integer;
var
  vCliente: TCliente;
  vQuantityInserted: integer;
begin
  if AQuantity = 0 then
    Exit(0);

  vQuantityInserted := 0;
  try
    EntityManager.StartTransaction;
    try
      while vQuantityInserted < AQuantity do
      begin
        vCliente := TCliente.Create;
        vCliente.Nome := TNameGeneratorUtil.PersonName;
        vCliente.CPF := TCPFGeneratorUtil.Generate(false);
        Insert(vCliente);

        Inc(vQuantityInserted);
      end;

      EntityManager.Commit;
    except
      EntityManager.Rollback;
      raise;
    end;
  finally
    Result := vQuantityInserted;
  end;
end;

function TClienteService.ListOfLastAdded(AQuantity: integer): TList<TCliente>;
begin
  Result := Repository.Find('', [], '{id} DESC', AQuantity);
end;

initialization
  Container.RegisterType<IClienteService, TClienteService>;

end.
