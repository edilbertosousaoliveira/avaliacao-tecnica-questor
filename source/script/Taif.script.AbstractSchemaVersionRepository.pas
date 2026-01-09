unit Taif.script.AbstractSchemaVersionRepository;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  Taif.script.SchemaVersionRepositoryIntf;

type

  TAbstractSchemaVersionRepository = class(TInterfacedObject, ISchemaVersionRepository)
  protected
    FConnection: TFDConnection;

    function TableName: string;
    function FieldNameVersao: string;

    function DDLCreateTable: string; virtual; abstract;
    function DMLUpdate: string; virtual; abstract;
  public
    constructor Create(AConnection: TFDConnection);

    function LastVersion: Integer;
    procedure SaveVersion(AVersion: Integer);
    procedure EnsureSchemaTable;
  end;

implementation

{ TAbstractSchemaVersionRepository }

constructor TAbstractSchemaVersionRepository.Create(AConnection: TFDConnection);
begin
  FConnection := AConnection;
end;

procedure TAbstractSchemaVersionRepository.EnsureSchemaTable;
begin
  FConnection.ExecSQL(DDLCreateTable);
end;

function TAbstractSchemaVersionRepository.FieldNameVersao: string;
begin
  Result := 'versao';
end;

function TAbstractSchemaVersionRepository.LastVersion: Integer;
begin
  Result := FConnection.ExecSQLScalar(
    Format('SELECT COALESCE(%s,0) FROM %s', [FieldNameVersao, TableName])
  );
end;

procedure TAbstractSchemaVersionRepository.SaveVersion(AVersion: Integer);
begin
  FConnection.ExecSQL(DMLUpdate, [AVersion]);
end;

function TAbstractSchemaVersionRepository.TableName: string;
begin
  Result := 'versao_banco';
end;

end.
