unit Taif.connection.EntityManager;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Taif.connection.EntityManagerIntf;


type

  TEntityManager = class(TInterfacedObject, IEntityManager)
  private
    FConnection: TFDConnection;
    FEntities: TObjectList<TObject>;
  public
    constructor Create;
    destructor Destroy; override;

    function Connection: TFDConnection;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;

    procedure Attach(AEntity: TObject);
  end;

implementation

uses
  Taif.connection.ConnectionManager, Taif.container.Container;

{ TEntityManager }

procedure TEntityManager.StartTransaction;
begin
  if not FConnection.InTransaction then
    FConnection.StartTransaction;
end;

procedure TEntityManager.Commit;
begin
  if FConnection.InTransaction then
    FConnection.Commit;
end;

function TEntityManager.Connection: TFDConnection;
begin
  Result := FConnection;
end;

constructor TEntityManager.Create;
begin
  FEntities := TObjectList<TObject>.Create;
  FConnection := TConnectionManager.CreateConnection();
end;

destructor TEntityManager.Destroy;
begin
  FEntities.Free;
  FConnection.Free;
  inherited;
end;

procedure TEntityManager.Rollback;
begin
  if FConnection.InTransaction then
    FConnection.Rollback;
end;

procedure TEntityManager.Attach(AEntity: TObject);
begin
  if not FEntities.Contains(AEntity) then
    FEntities.Add(AEntity);
end;

initialization
  Container.RegisterType<IEntityManager, TEntityManager>;

end.
