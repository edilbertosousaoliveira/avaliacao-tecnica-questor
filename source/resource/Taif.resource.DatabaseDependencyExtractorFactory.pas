unit Taif.resource.DatabaseDependencyExtractorFactory;

interface

uses
  System.SysUtils,
  Taif.connection.DatabaseType,
  Taif.resource.DependencyExtractorIntf;

type

  TDatabaseDependencyExtractorFactory = class
  public
    class function CreateExtractor(
      const ADatabaseType: TDatabaseType): IDependencyExtractor;
  end;

implementation

uses
  Taif.resource.PostgresDependencyExtractor, Taif.exception.Exceptions;

{ TDatabaseDependencyExtractorFactory }

class function TDatabaseDependencyExtractorFactory.CreateExtractor(
  const ADatabaseType: TDatabaseType): IDependencyExtractor;
begin
  case ADatabaseType of
    dbPostgreSQL:
      Result := TPostgresDependencyExtractor.Create;
  else
    raise EUnsupportedDatabaseException.Create(ADatabaseType);
  end;
end;

end.

