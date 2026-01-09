unit Taif.resource.DatabaseDependencyExtractorManager;

interface

uses
  Taif.connection.DatabaseType;

type

  TDatabaseDependencyExtractorManager = class
  public
    class procedure ExtractDependencies(ADatabaseType: TDatabaseType);
  end;

implementation

uses
  Taif.resource.DatabaseDependencyExtractorFactory,
  Taif.resource.DependencyExtractorIntf;

{ TDatabaseDependencyExtractorManager }

class procedure TDatabaseDependencyExtractorManager.ExtractDependencies(
  ADatabaseType: TDatabaseType);
var
  vExtractor: IDependencyExtractor;
begin
  vExtractor := TDatabaseDependencyExtractorFactory.CreateExtractor(ADatabaseType);
  vExtractor.ExtractDependencies;
end;

end.

