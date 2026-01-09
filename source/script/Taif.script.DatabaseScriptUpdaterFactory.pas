unit Taif.script.DatabaseScriptUpdaterFactory;

interface

uses
  System.SysUtils, FireDAC.Comp.Client,
  Taif.connection.DatabaseType, Taif.script.DatabaseScriptUpdaterIntf;

type

  TDatabaseScriptUpdaterFactory = class
  public
    class function CreateUpdater(
      ADatabaseType: TDatabaseType;
      AConnection: TFDConnection
    ): IDatabaseScriptUpdater;
  end;

implementation

uses
  Taif.script.PostgresDatabaseScriptUpdater,
  Taif.script.PostgresSchemaVersionRepository, Taif.exception.Exceptions;

{ TDatabaseScriptUpdaterFactory }

class function TDatabaseScriptUpdaterFactory.CreateUpdater(
  ADatabaseType: TDatabaseType;
  AConnection: TFDConnection
): IDatabaseScriptUpdater;
begin
  case ADatabaseType of
    dbPostgreSQL:
    begin
      Result := TPostgresDatabaseScriptUpdater.Create(
        AConnection,
        TPostgresSchemaVersionRepository.Create(AConnection)
      );
    end
  else
    raise EUnsupportedDatabaseException.Create(ADatabaseType);
  end;
end;

end.

