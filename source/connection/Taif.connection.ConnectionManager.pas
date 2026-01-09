unit Taif.connection.ConnectionManager;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  Taif.connection.ConfigConnection;

type
  TFDConnection = FireDAC.Comp.Client.TFDConnection;

  TConnectionManager = class
  public
    class function CreateConnection(AConfigConnection: TConfigConnection): TFDConnection; overload;
    class function CreateConnection: TFDConnection; overload;
  end;

implementation

uses
  Taif.connection.DatabaseType,
  Taif.connection.DatabaseProviderIntf, Taif.connection.DatabaseFactory,
  Taif.resource.DatabaseDependencyExtractorManager;

class function TConnectionManager.CreateConnection(
  AConfigConnection: TConfigConnection): TFDConnection;

var
  vProvider: IDatabaseProvider;
  vMessageLowerCase: string;
begin
  Result := TFDConnection.Create(nil);
  try
    vProvider := TDatabaseFactory.CreateProvider(
      AConfigConnection.DatabaseType,
      AConfigConnection.Host,
      AConfigConnection.Database,
      AConfigConnection.User,
      AConfigConnection.Password,
      AConfigConnection.Port
    );

    vProvider.ConfigureConnection(Result);

    repeat
      try
        Result.Open;
      except
        on E: Exception do
        begin
          vMessageLowerCase := AnsiLowerCase(E.Message);
          if pos('cannot load vendor library', vMessageLowerCase) > 0 then
          begin
            TDatabaseDependencyExtractorManager.ExtractDependencies(AConfigConnection.DatabaseType);
          end
          else
          if (pos(LowerCase(AConfigConnection.Database), vMessageLowerCase) > 0) and
             (pos('não existe', vMessageLowerCase) > 0) then
          begin
            vProvider.CreateDatabaseIfNotExists;
          end
          else
            raise;
        end;
      end;
    until (Result.Connected);
  except
    if Assigned(Result) then
      FreeAndNil(Result);
    raise;
  end;
end;

class function TConnectionManager.CreateConnection: TFDConnection;
var
  vConfigConnection: TConfigConnection;
begin
  vConfigConnection := TConfigConnection.Create;
  try
    Result := CreateConnection(vConfigConnection);
  finally
    vConfigConnection.Free;
  end;
end;

end.

