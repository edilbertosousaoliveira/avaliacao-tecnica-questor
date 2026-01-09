unit Taif.script.DatabaseScriptUpdaterManager;

interface

type

  TDatabaseScriptUpdaterManager = class
  public
    class procedure UpdateDatabase;
  end;

implementation

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  Taif.connection.ConnectionManager, Taif.script.DatabaseScriptUpdaterIntf,
  Taif.script.DatabaseScriptUpdaterFactory, Taif.connection.ConfigConnection;

class procedure TDatabaseScriptUpdaterManager.UpdateDatabase;
var
  vConnection: TFDConnection;
  vConfigConnection: TConfigConnection;
  vDatabaseScriptUpdater: IDatabaseScriptUpdater;
begin
  vConnection := nil;
  vConfigConnection := nil;
  try
    vConnection := TConnectionManager.CreateConnection;
    vConfigConnection := TConfigConnection.Create;

    vDatabaseScriptUpdater := TDatabaseScriptUpdaterFactory.CreateUpdater(
      vConfigConnection.DatabaseType, vConnection
    );
    vDatabaseScriptUpdater.UpdateDatabase;
  finally
    if Assigned(vConnection) then
      FreeAndNil(vConnection);

    if Assigned(vConfigConnection) then
      FreeAndNil(vConfigConnection);
  end;
end;

end.

