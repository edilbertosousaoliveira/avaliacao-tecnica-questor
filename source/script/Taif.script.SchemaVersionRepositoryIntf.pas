unit Taif.script.SchemaVersionRepositoryIntf;

interface

type

  ISchemaVersionRepository = interface(IInterface)
    ['{D943DB62-7AA6-441D-A7BA-5B1261A9B0C1}']

    function LastVersion: Integer;
    procedure SaveVersion(AVersion: Integer);
    procedure EnsureSchemaTable;
  end;

implementation

end.
