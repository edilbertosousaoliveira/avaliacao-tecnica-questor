unit Taif.connection.PostgresProvider;

interface

uses
  System.SysUtils, Variants,
  FireDAC.Comp.Client, FireDAC.VCLUI.Wait,
  Taif.connection.DatabaseProviderIntf;

type

  TPostgresProvider = class(TInterfacedObject, IDatabaseProvider)
  private
    FHost: string;
    FDatabase: string;
    FUser: string;
    FPassword: string;
    FPort: Integer;
  public
    constructor Create(const AHost, ADatabase, AUser, APassword: string;
      const APort: Integer);

    procedure ConfigureConnection(AConnection: TFDConnection);
    procedure CreateDatabaseIfNotExists;
  end;

implementation

uses
  FireDAC.Stan.Def, FireDAC.Phys.PG, Taif.connection.PostgresPhysDriverLink;

{ TPostgresProvider }

constructor TPostgresProvider.Create(const AHost, ADatabase, AUser,
  APassword: string; const APort: Integer);
begin
  FHost := AHost;
  FDatabase := ADatabase;
  FUser := AUser;
  FPassword := APassword;
  FPort := APort;
end;

procedure TPostgresProvider.ConfigureConnection(AConnection: TFDConnection);
begin
  AConnection.Params.Clear;
  AConnection.DriverName := 'PG';
  AConnection.Params.Add('Server=' + FHost);
  AConnection.Params.Add('Port=' + FPort.ToString);
  AConnection.Params.Add('Database=' + FDatabase);
  AConnection.Params.Add('User_Name=' + FUser);
  AConnection.Params.Add('Password=' + FPassword);

  TPostgresPhysDriverLink.Instance;
end;

procedure TPostgresProvider.CreateDatabaseIfNotExists;
var
  vConn: TFDConnection;
begin
  vConn := TFDConnection.Create(nil);
  try
    vConn.DriverName := 'PG';
    vConn.Params.Add('Server=' + FHost);
    vConn.Params.Add('Port=' + FPort.ToString);
    vConn.Params.Add('Database=postgres');
    vConn.Params.Add('User_Name=' + FUser);
    vConn.Params.Add('Password=' + FPassword);

    vConn.Connected := True;

    if VarToStrDef(
         vConn.ExecSQLScalar(
           Format('SELECT 1 FROM pg_database WHERE datname = %s', [QuotedStr(FDatabase)])
         ),
         ''
      ) <> '1' then
    begin
      vConn.ExecSQL(Format('CREATE DATABASE %s;', [FDatabase]));
    end;
  finally
    vConn.Free;
  end;
end;

end.
