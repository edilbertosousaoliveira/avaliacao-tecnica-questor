unit Taif.service.CarroService;

interface

uses
  System.Generics.Collections,
  Taif.service.AbstractService, Taif.entity.Carro,
  Taif.repository.CarroRepositoryIntf, Taif.service.CarroServiceIntf,
  Taif.service.CarroModeloServiceIntf, Taif.connection.EntityManagerIntf;

type

  TCarroService = class(TAbstractService<TCarro, ICarroRepository>,
    ICarroService)
  strict private
    _CarroModeloService: ICarroModeloService;
  private
    function GetCarroModeloService: ICarroModeloService;
    property CarroModeloService: ICarroModeloService read GetCarroModeloService;
  private
    function  ExistsModeloAno(AEntity: TCarro): boolean;
    procedure ValidateDuplicateModeloAno(AEntity: TCarro);
  protected
    procedure DoValidateInsert(AEntity: TCarro); override;
  public
    constructor Create; overload; override;
    constructor Create(
      AEntityManager: IEntityManager;
      ARepository: ICarroRepository;
      ACarroModeloService: ICarroModeloService
    ); overload;

    function InserirDadosBD(AQuantity: integer): integer;
    function RandomList(AQuantity: integer): TList<TCarro>;
  end;

implementation

uses
  System.SysUtils,
  Taif.util.Generators, Taif.entity.CarroModelo, Taif.exception.Exceptions;

{ TCarroService }

constructor TCarroService.Create;
begin
  inherited;
  _CarroModeloService := nil;
end;

constructor TCarroService.Create(
  AEntityManager: IEntityManager;
  ARepository: ICarroRepository;
  ACarroModeloService: ICarroModeloService
);
begin
  inherited Create(AEntityManager, ARepository);
  _CarroModeloService := ACarroModeloService;
end;

procedure TCarroService.DoValidateInsert(AEntity: TCarro);
begin
  inherited;
  ValidateDuplicateModeloAno(AEntity);
end;

function TCarroService.ExistsModeloAno(AEntity: TCarro): boolean;
var
  vListaCarro: TList<TCarro>;
begin
  vListaCarro := Repository.FindWhere(
    '{CarroModeloId} = :CarroModeloId AND {AnoLancamento} = :AnoLancamento',
    [AEntity.CarroModeloId, AEntity.AnoLancamento]
  );
  try
    Result := vListaCarro.Count > 1;
  finally
    vListaCarro.Free;
  end;
end;

function TCarroService.GetCarroModeloService: ICarroModeloService;
begin
  if _CarroModeloService = nil then
  begin
    raise ERequiredField.Create(
      'CarroModeloService', Self, 'GetCarroModeloService'
    );
  end;
  Result := _CarroModeloService;
end;

function TCarroService.InserirDadosBD(AQuantity: integer): integer;

  procedure _GeneratorCarModelYear(
    out ACarModelYear, ANameModel: string;
    out AYear: integer
  );
  var
    vCarModelYearWords: TArray<string>;
  begin
    ACarModelYear := TNameGeneratorUtil.CarModelYear;
    ANameModel := '';
    AYear := 0;

    vCarModelYearWords := ACarModelYear.Split([' ']);
    if Length(vCarModelYearWords) > 0 then
      ANameModel := vCarModelYearWords[0];

    if Length(vCarModelYearWords) > 1 then
      AYear := vCarModelYearWords[1].ToInteger;
  end;

var
  vQuantityInserted: integer;
  vQuantityAttempt: integer;
  vCarro: TCarro;
  vCarroModelo: TCarroModelo;
  vCarModelYear: string;
  vCarNameModel: string;
  vCarYear: integer;
begin
  if AQuantity = 0 then
    Exit(0);

  vQuantityInserted := 0;
  try
    EntityManager.StartTransaction;
    try
      vQuantityAttempt := 0;
      while vQuantityInserted < AQuantity do
      begin
        _GeneratorCarModelYear(vCarModelYear, vCarNameModel, vCarYear);

        vCarro := TCarro.Create;
        vCarro.Nome := vCarModelYear;
        vCarro.AnoLancamento := vCarYear;

        vCarroModelo := CarroModeloService.FindByDescricao(vCarNameModel);
        if vCarroModelo = nil then
        begin
          vCarroModelo := TCarroModelo.Create;
          vCarroModelo.Descricao := vCarNameModel;
          CarroModeloService.Insert(vCarroModelo);
        end;

        vCarro.CarroModeloId := vCarroModelo.Id;

        if ExistsModeloAno(vCarro) then
        begin
          Inc(vQuantityAttempt);
          vCarro.Free;

          if vQuantityAttempt > 10 then
            Break
          else
            Continue;
        end
        else
          vQuantityAttempt := 0;

        Insert(vCarro);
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

function TCarroService.RandomList(AQuantity: integer): TList<TCarro>;
var
  vListaCarro: TList<TCarro>;
  vCarro: TCarro;
  vIdx: integer;
begin
  Result := TList<TCarro>.Create;
  try
    if AQuantity = 0 then
      Exit;

    vListaCarro := Repository.FindAll;
    try
      if vListaCarro.Count <= AQuantity then
        Result.AddRange(vListaCarro)
      else
      begin
        Randomize;
        while Result.Count < AQuantity do
        begin
          vIdx := Random(vListaCarro.Count);
          vCarro := vListaCarro.Items[vIdx];
          if not Result.Contains(vCarro) then
            Result.Add(vCarro);
        end;
      end;
    finally
      vListaCarro.Free;
    end;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

procedure TCarroService.ValidateDuplicateModeloAno(AEntity: TCarro);
begin
  if ExistsModeloAno(AEntity) then
  begin
    raise EDuplicateEntryException.CreateFmt(
      'Modelo %d e Ano %d já cadastrado!',
      [AEntity.CarroModeloId, AEntity.AnoLancamento])
    ;
  end;
end;

initialization
  Container.RegisterType<ICarroService, TCarroService>;

end.
