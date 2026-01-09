unit Taif.connection.PostgresPhysDriverLink;

interface

uses
  System.SysUtils,
  FireDAC.Phys.PGDef, FireDAC.Stan.Intf, FireDAC.Phys, FireDAC.Phys.PG;

type

  TPostgresPhysDriverLink = class
  private
    class var FInstance: TPostgresPhysDriverLink;

  strict private
    FFDPhysPgDriverLink: TFDPhysPgDriverLink;

    class function GetInstance: TPostgresPhysDriverLink; static;

    constructor Create();
    destructor Destroy(); override;
  public
    property FDPhysPgDriverLink: TFDPhysPgDriverLink read FFDPhysPgDriverLink;

    class property Instance: TPostgresPhysDriverLink read GetInstance;
  end;

implementation

{ TPostgresPhysDriverLink }

constructor TPostgresPhysDriverLink.Create;
begin
  FFDPhysPgDriverLink := TFDPhysPgDriverLink.Create(nil);
  FFDPhysPgDriverLink.VendorLib := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'client-db\libpq.dll';
end;

destructor TPostgresPhysDriverLink.Destroy;
begin
  if Assigned(FFDPhysPgDriverLink) then
    FreeAndNil(FFDPhysPgDriverLink);

  inherited;
end;

class function TPostgresPhysDriverLink.GetInstance: TPostgresPhysDriverLink;
begin
  if not Assigned(FInstance) then
    FInstance := TPostgresPhysDriverLink.Create();

  Result := FInstance;
end;

initialization

finalization
  if Assigned(TPostgresPhysDriverLink.FInstance) then
    FreeAndNil(TPostgresPhysDriverLink.FInstance);

end.
