unit Taif.service.SorteioService;

interface

uses
  System.Generics.Collections,
  Taif.repository.SorteioRepositoryIntf, Taif.entity.Cliente,
  Taif.service.SorteioServiceIntf;

type

  TSorteioService = class(TInterfacedObject, ISorteioService)
  private
    FRepository: ISorteioRepository;
    function GetRepository: ISorteioRepository;

    property Repository: ISorteioRepository read GetRepository;
  public
    constructor Create; overload;
    constructor Create(ARepository: ISorteioRepository); overload;

    function ClientesSorteados: TList<TCliente>;
  end;

implementation

uses
  Taif.exception.Exceptions, Taif.container.Container;

{ TSorteioService }

constructor TSorteioService.Create;
begin
  FRepository := nil;
end;

function TSorteioService.ClientesSorteados: TList<TCliente>;
begin
  Result := Repository.ClientesSorteados;
end;

constructor TSorteioService.Create(ARepository: ISorteioRepository);
begin
  inherited Create;
  FRepository := ARepository;
end;

function TSorteioService.GetRepository: ISorteioRepository;
begin
  if FRepository = nil then
    raise ERequiredField.Create('Repository', Self, 'GetRepository');
  Result := FRepository;
end;

initialization
  Container.RegisterType<ISorteioService, TSorteioService>;

end.
