unit Taif.service.VendaService;

interface

uses
  System.Generics.Collections,
  Taif.service.AbstractService, Taif.entity.Venda,
  Taif.repository.VendaRepositoryIntf, Taif.dto.ClienteQtdVendasDto,
  Taif.connection.EntityManagerIntf, Taif.service.ClienteServiceIntf,
  Taif.service.CarroServiceIntf, Taif.service.VendaServiceIntf,
  Taif.service.VendaItemServiceIntf;

type

  TVendaService = class(TAbstractService<TVenda, IVendaRepository>,
    IVendaService)
  strict private
    _ClienteService: IClienteService;
    _CarroService: ICarroService;
    _VendaItemService: IVendaItemService;
  private
    function GetCarroService: ICarroService;
    function GetClienteService: IClienteService;
    function GetVendaItemService: IVendaItemService;

    property ClienteService: IClienteService read GetClienteService;
    property CarroService: ICarroService read GetCarroService;
    property VendaItemService: IVendaItemService read GetVendaItemService;
  private
    procedure InsertVendaItem(AEntity: TVenda);
  protected
    procedure DoBeforeInsert(AEntity: TVenda); override;
    procedure DoAfterInsert(AEntity: TVenda); override;
  public
    constructor Create; overload; override;
    constructor Create(
      AEntityManager: IEntityManager;
      ARepository: IVendaRepository; AClienteService: IClienteService;
      ACarroService: ICarroService;
      AVendaItemService: IVendaItemService
    ); overload;

    function InserirDadosBD: integer;

    function QuantidadeVendaModelo(ACarroModeloDescricao: string): integer;

    function QuantidadeVendaModeloPorCliente(
      ACarroModeloDescricao: string): TList<TClienteQtdVendasDto>;

    function QuantidadeClientesSemVenda: integer;
    procedure DeleteVendasClientesNaoSorteados;
  end;

implementation

uses
  System.SysUtils,
  Taif.entity.Cliente, Taif.exception.Exceptions, Taif.entity.Carro;

{ TVendaService }

constructor TVendaService.Create;
begin
  inherited;
  _ClienteService := nil;
  _CarroService := nil;
  _VendaItemService := nil;
end;

constructor TVendaService.Create(
  AEntityManager: IEntityManager;
  ARepository: IVendaRepository;
  AClienteService: IClienteService;
  ACarroService: ICarroService;
  AVendaItemService: IVendaItemService
);
begin
  inherited Create(AEntityManager, ARepository);
  _ClienteService := AClienteService;
  _CarroService := ACarroService;
  _VendaItemService := AVendaItemService;
end;

procedure TVendaService.DeleteVendasClientesNaoSorteados;
begin
  EntityManager.StartTransaction;
  try
    Repository.DeleteVendasClientesNaoSorteados;
    EntityManager.Commit;
  except
    EntityManager.Rollback;
  end;
end;

procedure TVendaService.DoAfterInsert(AEntity: TVenda);
begin
  inherited;
  InsertVendaItem(AEntity);
end;

procedure TVendaService.DoBeforeInsert(AEntity: TVenda);
begin
  inherited;
  AEntity.DataHora := now;
end;

function TVendaService.GetCarroService: ICarroService;
begin
  if _CarroService = nil then
    raise ERequiredField.Create('CarroService', Self, 'GetCarroService');
  Result := _CarroService;
end;

function TVendaService.GetClienteService: IClienteService;
begin
  if _ClienteService = nil then
    raise ERequiredField.Create('ClienteService', Self, 'GetClienteService');
  Result := _ClienteService;
end;

function TVendaService.GetVendaItemService: IVendaItemService;
begin
  if _VendaItemService = nil then
    raise ERequiredField.Create('VendaItemService', Self, 'GetVendaItemService');
  Result := _VendaItemService;
end;

function TVendaService.InserirDadosBD: integer;
var
  vVenda: TVenda;
  vVendaItem: TVendaItem;
  vQuantityInserted: integer;
  vListaCliente: TList<TCliente>;
  vCliente: TCliente;
  vListaCarro: TList<TCarro>;
  vIdxCarro: integer;
begin
  vQuantityInserted := 0;
  vListaCliente := nil;
  vListaCarro := nil;
  try
    vListaCliente := ClienteService.ListOfLastAdded(5);
    if vListaCliente.Count = 0 then
      Exit(0);

    vListaCarro := CarroService.RandomList(5);
    if vListaCarro.Count = 0 then
      Exit(0);

    vIdxCarro := 0;
    EntityManager.StartTransaction;
    try
      for vCliente in vListaCliente do
      begin
        if vIdxCarro > vListaCarro.Count-1 then
          Break;

        vVenda := TVenda.Create;
        EntityManager.Attach(vVenda);
        vVenda.ClienteId := vCliente.Id;

        vVendaItem := TVendaItem.Create;
        EntityManager.Attach(vVendaItem);
        vVendaItem.CarroId := vListaCarro.Items[vIdxCarro].Id;

        vVenda.ListaVendaItem.Add(vVendaItem);

        Insert(vVenda);
        Inc(vQuantityInserted);
        Inc(vIdxCarro);
      end;
      EntityManager.Commit;
    except
      EntityManager.Rollback;
      raise;
    end;
  finally
    Result := vQuantityInserted;

    if Assigned(vListaCliente) then
      vListaCliente.Free;

    if Assigned(vListaCarro) then
      vListaCarro.Free;
  end;
end;

procedure TVendaService.InsertVendaItem(AEntity: TVenda);
var
  vVendaItem: TVendaItem;
begin
  if AEntity.ListaVendaItem = nil then
    Exit;

  for vVendaItem in AEntity.ListaVendaItem do
  begin
    vVendaItem.VendaId := AEntity.Id;
    VendaItemService.Insert(vVendaItem);
  end;
end;

function TVendaService.QuantidadeClientesSemVenda: integer;
begin
  Result := Repository.QuantidadeClientesSemVenda;
end;

function TVendaService.QuantidadeVendaModelo(
  ACarroModeloDescricao: string): integer;
begin
  Result := Repository.QuantidadeVendaModelo(ACarroModeloDescricao);
end;

function TVendaService.QuantidadeVendaModeloPorCliente(
  ACarroModeloDescricao: string): TList<TClienteQtdVendasDto>;
begin
  Result := Repository.QuantidadeVendaModeloPorCliente(ACarroModeloDescricao);
end;

initialization
  Container.RegisterType<IVendaService, TVendaService>;

end.
