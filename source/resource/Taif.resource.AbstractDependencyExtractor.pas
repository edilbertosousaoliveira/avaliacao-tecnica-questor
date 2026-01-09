unit Taif.resource.AbstractDependencyExtractor;

interface

uses
  System.SysUtils, System.Classes, Winapi.Windows,
  Taif.resource.DependencyExtractorIntf;

type

  TResourceInfo = record
    ResName: string;
    ResFileName: string;
  end;

  TAbstractDependencyExtractor = class(TInterfacedObject, IDependencyExtractor)
  protected
    function AppPath: string;
    function TargetPath: string;
    procedure ForceTargetPath;
    function ResourceInfoList: TArray<TResourceInfo>;

    procedure ExtractResource(const AResName, AFileName: string);
    procedure ExtractByResourceNameRC;

    function ResourcePrefix: string; virtual; abstract;
    function DoTargetPath: string; virtual; abstract;
    procedure DoExtractDependencies; virtual; abstract;
  public
    procedure ExtractDependencies;
  end;

implementation

{ TAbstractDependencyExtractor }

function TAbstractDependencyExtractor.AppPath: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
end;

procedure TAbstractDependencyExtractor.ExtractByResourceNameRC;
var
  vResourceInfo: TResourceInfo;
  vTargetPath: string;
begin
  vTargetPath := TargetPath;
  for vResourceInfo in ResourceInfoList do
  begin
    if not vResourceInfo.ResFileName.IsEmpty then
      ExtractResource(vResourceInfo.ResName, vTargetPath + vResourceInfo.ResFileName);
  end;
end;

procedure TAbstractDependencyExtractor.ExtractDependencies;
begin
  ForceTargetPath;
  DoExtractDependencies;
end;

function TAbstractDependencyExtractor.ResourceInfoList: TArray<TResourceInfo>;
var
  vResStream: TResourceStream;
  vResContent: TStringList;
  vIdxContent: integer;
  vTextsLine: TArray<string>;
  vLengthResult: integer;
  vResName: string;
  vResNameRC: string;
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

        Inc(vLengthResult);
        SetLength(Result, vLengthResult);

        Result[vLengthResult-1].ResName := vResName;

        Result[vLengthResult-1].ResFileName := '';
        if Length(vTextsLine) > 2 then
        begin
          Result[vLengthResult-1].ResFileName := vTextsLine[Length(vTextsLine)-1]
            .Replace('"','',[rfReplaceAll]).Replace('..\','',[rfReplaceAll])
          ;
          Result[vLengthResult-1].ResFileName := ExtractFileName(Result[vLengthResult-1].ResFileName);
        end;
      end;
    finally
      vResContent.Free;
    end;
  finally
    vResStream.Free;
  end;
end;

function TAbstractDependencyExtractor.TargetPath: string;
begin
  Result := IncludeTrailingPathDelimiter(DoTargetPath);
end;

procedure TAbstractDependencyExtractor.ExtractResource(
  const AResName, AFileName: string);
var
  vResStream: TResourceStream;
begin
  vResStream := TResourceStream.Create(HInstance, AResName, RT_RCDATA);
  try
    vResStream.SaveToFile(AFileName);
  finally
    vResStream.Free;
  end;
end;

procedure TAbstractDependencyExtractor.ForceTargetPath;
begin
  if not TargetPath.IsEmpty then
    ForceDirectories(TargetPath);
end;

end.

