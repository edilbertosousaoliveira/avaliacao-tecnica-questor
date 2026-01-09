unit Taif.connection.DatabaseFactory;

interface

uses
  System.SysUtils,
  Taif.connection.DatabaseProviderIntf, Taif.connection.DatabaseType;

type

  TDatabaseFactory = class
  public
    class function CreateProvider(
      const AType: TDatabaseType;
      const AHost, ADatabase, AUser, APassword: string;
      const APort: Integer
    ): IDatabaseProvider;
  end;

implementation

uses
  Taif.connection.PostgresProvider, Taif.exception.Exceptions;

{ TDatabaseFactory }

class function TDatabaseFactory.CreateProvider(
  const AType: TDatabaseType;
  const AHost, ADatabase, AUser, APassword: string;
  const APort: Integer
): IDatabaseProvider;
begin
  case AType of
    dbPostgreSQL:
      Result := TPostgresProvider.Create(
        AHost, ADatabase, AUser, APassword, APort
      );
  else
    raise EUnsupportedDatabaseException.Create(AType);
  end;
end;

end.

