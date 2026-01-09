unit Taif.script.AbstractDatabaseScriptUpdater;

interface

uses
  System.SysUtils, System.Classes, Winapi.Windows,
  FireDAC.Comp.Client, FireDAC.Comp.Script, FireDAC.Comp.ScriptCommands,
  Taif.script.DatabaseScriptUpdaterIntf,
  Taif.script.SchemaVersionRepositoryIntf;

type

  TScriptInfo = record
    Version: integer;
    SQL: string;
  end;

  TAbstractDatabaseScriptUpdater = class(TInterfacedObject, IDatabaseScriptUpdater)
  private
    FFDScript: TFDScript;

    function Scripts(ALastVersion: integer): TArray<TScriptInfo>;
  protected
    FConnection: TFDConnection;
    FSchemaVersionRepository: ISchemaVersionRepository;

    function LoadSQLFromResource(const AResName: string): string;
    procedure ExecuteScript(const AScriptInfo: TScriptInfo);

    function ResourcePrefix: string; virtual; abstract;
  public
    constructor Create(AConnection: TFDConnection;
      ASchemaVersionRepository: ISchemaVersionRepository);
    destructor Destroy; override;

    procedure UpdateDatabase;
  end;

implementation

uses Taif.exception.Exceptions;

constructor TAbstractDatabaseScriptUpdater.Create(AConnection: TFDConnection;
  ASchemaVersionRepository: ISchemaVersionRepository);
begin
  FConnection := AConnection;
  FSchemaVersionRepository := ASchemaVersionRepository;

  FFDScript := TFDScript.Create(nil);
  FFDScript.Connection := FConnection;
  FFDScript.ScriptOptions.BreakOnError := true;
end;

procedure TAbstractDatabaseScriptUpdater.UpdateDatabase;
var
  vLastVersion: Integer;
  vScriptInfo: TScriptInfo;
begin
  FSchemaVersionRepository.EnsureSchemaTable;
  vLastVersion := FSchemaVersionRepository.LastVersion;

  FConnection.StartTransaction;
  try
    for vScriptInfo in Scripts(vLastVersion) do
      ExecuteScript(vScriptInfo);
    FConnection.Commit;
  except
    FConnection.Rollback;
    raise;
  end;
end;

destructor TAbstractDatabaseScriptUpdater.Destroy;
begin
  if Assigned(FFDScript) then
    FreeAndNil(FFDScript);
  inherited;
end;

procedure TAbstractDatabaseScriptUpdater.ExecuteScript(
  const AScriptInfo: TScriptInfo);
begin
  FFDScript.SQLScripts.Clear;
  FFDScript.SQLScripts.Add.SQL.Text := AScriptInfo.SQL;

  FFDScript.ValidateAll;
  FFDScript.ExecuteAll;

  if FFDScript.TotalErrors > 0 then
    raise EUpdateScriptError.Create(AScriptInfo.Version);

  FSchemaVersionRepository.SaveVersion(AScriptInfo.Version);
end;

function TAbstractDatabaseScriptUpdater.LoadSQLFromResource(
  const AResName: string): string;
var
  vResStream: TResourceStream;
  vResContent: TStringList;
begin
  vResStream := TResourceStream.Create(HInstance, AResName, RT_RCDATA);
  try
    vResContent := TStringList.Create;
    try
      vResContent.LoadFromStream(vResStream);
      Result := vResContent.Text;
    finally
      vResContent.Free;
    end;
  finally
    vResStream.Free;
  end;
end;

function TAbstractDatabaseScriptUpdater.Scripts(
  ALastVersion: integer): TArray<TScriptInfo>;
var
  vResStream: TResourceStream;
  vResContent: TStringList;
  vIdxContent: integer;
  vTextsLine: TArray<string>;
  vLengthResult: integer;
  vResName: string;
  vResNameRC: string;
  vVersion: integer;
begin
  vLengthResult := 0;
  SetLength(Result, vLengthResult);

  vResNameRC := ResourcePrefix + '_rc';
  vResStream := TResourceStream.Create(HInstance, vResNameRC, RT_RCDATA);
  try
    vResContent := TStringList.Create;
    try
      vResContent.LoadFromStream(vResStream);
      for vIdxContent := 0 to vResContent.Count-1 do
      begin
        vTextsLine := vResContent.Strings[vIdxContent].Split([' ']);
        if Length(vTextsLine) = 0 then
          Continue;

        vResName := vTextsLine[0];
        if SameText(vResName, vResNameRC) then
          Continue;

        vVersion := vResName.Substring(vResName.LastDelimiter('_')+1).ToInteger;
        if vVersion <= ALastVersion then
          Continue;

        Inc(vLengthResult);
        SetLength(Result, vLengthResult);

        Result[vLengthResult-1].Version := vVersion;

        Result[vLengthResult-1].SQL := '';
        if Length(vTextsLine) > 1 then
          Result[vLengthResult-1].SQL := LoadSQLFromResource(vResName);
      end;
    finally
      vResContent.Free;
    end;
  finally
    vResStream.Free;
  end;
end;

end.
