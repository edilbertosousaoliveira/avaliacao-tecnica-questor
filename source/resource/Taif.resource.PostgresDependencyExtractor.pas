unit Taif.resource.PostgresDependencyExtractor;

interface

uses
  System.SysUtils, System.Classes,
  Taif.resource.AbstractDependencyExtractor;

type

  TPostgresDependencyExtractor = class(TAbstractDependencyExtractor)
  protected
    function DoTargetPath: string; override;
    function ResourcePrefix: string; override;
    procedure DoExtractDependencies; override;
  end;

implementation

{ TPostgresDependencyExtractor }


{ TPostgresDependencyExtractor }

procedure TPostgresDependencyExtractor.DoExtractDependencies;
begin
  inherited;
  ExtractByResourceNameRC;
end;

function TPostgresDependencyExtractor.ResourcePrefix: string;
begin
  Result := 'cl_db_pg';
end;

function TPostgresDependencyExtractor.DoTargetPath: string;
begin
  Result := AppPath + 'client-db';
end;

end.

