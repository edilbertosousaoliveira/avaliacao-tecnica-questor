unit Taif.script.PostgresDatabaseScriptUpdater;

interface

uses
  Taif.script.AbstractDatabaseScriptUpdater;

type

  TPostgresDatabaseScriptUpdater = class(TAbstractDatabaseScriptUpdater)
  protected
    function ResourcePrefix: string; override;
  end;

implementation

{ TPostgresDatabaseScriptUpdater }

function TPostgresDatabaseScriptUpdater.ResourcePrefix: string;
begin
  Result := 'script_db_pg';
end;

end.
