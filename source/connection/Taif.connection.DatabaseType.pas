unit Taif.connection.DatabaseType;

interface

type

  TDatabaseType = (dbNone, dbPostgreSQL);

  TDatabaseTypeHelper = record helper for TDatabaseType
  public
    function Name: string;
  end;

implementation

uses
  TypInfo;

{ TDatabaseTypeHelper }

function TDatabaseTypeHelper.Name: string;
begin
  Result := GetEnumName(TypeInfo(TDatabaseType), Ord(Self));
end;

end.

