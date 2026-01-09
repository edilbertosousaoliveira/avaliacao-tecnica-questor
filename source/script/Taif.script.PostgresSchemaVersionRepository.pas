unit Taif.script.PostgresSchemaVersionRepository;

interface

uses
  System.SysUtils,
  Taif.script.AbstractSchemaVersionRepository;

type

  TPostgresSchemaVersionRepository = class(TAbstractSchemaVersionRepository)
  protected
    function DDLCreateTable: string; override;
    function DMLUpdate: string; override;
  end;

implementation

{ TPostgresSchemaVersionRepository }

function TPostgresSchemaVersionRepository.DDLCreateTable: string;
begin
  Result := Format(
    'CREATE TABLE IF NOT EXISTS %s ( ' +
    '  id INTEGER NOT NULL, ' +
    '  %s INTEGER NOT NULL, '+
    '  CONSTRAINT pk_%s PRIMARY KEY(id) ' +
    ');',
    [TableName, FieldNameVersao, TableName]
  );
end;

function TPostgresSchemaVersionRepository.DMLUpdate: string;
begin
  Result := Format(
    'INSERT INTO %s (id, %s) '+
    'VALUES (1, :%s) ' +
    'ON CONFLICT (id) ' +
    'DO UPDATE SET '+
    '  %s' + ' = EXCLUDED.%s;',
    [TableName, FieldNameVersao, FieldNameVersao, FieldNameVersao, FieldNameVersao]
  );
end;

end.
