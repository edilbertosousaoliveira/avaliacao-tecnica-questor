unit Taif.container.Container;

interface

uses
  System.Rtti, System.SysUtils, System.Generics.Collections, System.TypInfo;

type

  TResolveContext = class;

  TContainer = class
  private
    type
      TRegistration = record
        ImplClass: TClass;
        Instance: TObject;
      end;
  private
    class var
      FInstance: TContainer;

    FRttiContext: TRttiContext;
    FRegistry: TDictionary<TGUID, TRegistration>;

    constructor Create;

    function ResolveByGuid(
      const AGuid: TGUID;
      AResolveContext: TResolveContext
    ): IInterface;

    function IsParamCompatible(
      const AParam: TRttiParameter;
      const AValue: TValue
    ): boolean;
    function CanResolve(ATypeInfo: PTypeInfo): boolean;

    function ResolveInternal<TInterface: IInterface>(
      AResolveContext: TResolveContext;
      const AArgsValues: array of TValue
    ): TInterface;

    function CreateInstance(
      AClass: TClass;
      const AArgsValues: array of TValue;
      AResolveContext: TResolveContext
    ): TObject;
  public
    class function Instance: TContainer;
    destructor Destroy; override;

    procedure RegisterType<TInterface: IInterface; TImplementation: class>;

    function Resolve<TInterface: IInterface>: TInterface; overload;
    function Resolve<TInterface: IInterface>(
      const AArgsValues: array of TValue): TInterface; overload;
  end;


  TResolveContext = class
  private
    FInstances: TDictionary<TGUID, IInterface>;
  public
    constructor Create;
    destructor Destroy; override;

    function TryGet(const AGuid: TGUID; out AIntf: IInterface): boolean;
    procedure Add(const AGuid: TGUID; const AIntf: IInterface);
  end;

function Container: TContainer;

implementation

uses
  Taif.exception.Exceptions;

function Container: TContainer;
begin
  Result := TContainer.Instance;
end;

{ TContainer }

function TContainer.CanResolve(ATypeInfo: PTypeInfo): boolean;
begin
  Result := (ATypeInfo.Kind = tkInterface) and
    FRegistry.ContainsKey(GetTypeData(ATypeInfo)^.Guid)
  ;
end;

constructor TContainer.Create;
begin
  FRegistry := TDictionary<TGUID, TRegistration>.Create;
end;

destructor TContainer.Destroy;
begin
  FRegistry.Free;
  inherited;
end;

class function TContainer.Instance: TContainer;
begin
  if not Assigned(FInstance) then
    FInstance := TContainer.Create;
  Result := FInstance;
end;

function TContainer.IsParamCompatible(
  const AParam: TRttiParameter;
  const AValue: TValue
): boolean;
begin
  Result := AParam.ParamType.Handle = AValue.TypeInfo;
end;

procedure TContainer.RegisterType<TInterface, TImplementation>;
var
  vRegistration: TRegistration;
begin
  vRegistration.ImplClass := TImplementation;
  vRegistration.Instance := nil;

  FRegistry.AddOrSetValue(
    GetTypeData(TypeInfo(TInterface))^.Guid,
    vRegistration
  );
end;

function TContainer.CreateInstance(
  AClass: TClass;
  const AArgsValues: array of TValue;
  AResolveContext: TResolveContext
): TObject;
var
  vRttiType: TRttiType;
  vRttiMethod: TRttiMethod;
  vBestRttiMethod: TRttiMethod;
  vRttiParameters: TArray<TRttiParameter>;
  vArgsValues: TArray<TValue>;
  vIdxParam: integer;
  vScore: integer;
  vBestScore: integer;
  vResolvedIntf: IInterface;
begin
  vRttiType := FRttiContext.GetType(AClass);
  vBestRttiMethod := nil;
  vBestScore := -1;

  for vRttiMethod in vRttiType.GetMethods do
  begin
    if vRttiMethod.IsConstructor then
    begin
      vRttiParameters := vRttiMethod.GetParameters;

      if Length(AArgsValues) > Length(vRttiParameters) then
        Continue;

      vScore := 0;
      for vIdxParam := Low(vRttiParameters) to High(vRttiParameters) do
      begin
        if vIdxParam <= High(AArgsValues) then
        begin
          if not IsParamCompatible(vRttiParameters[vIdxParam], AArgsValues[vIdxParam]) then
          begin
            vScore := -1;
            Break;
          end;
        end
        else
        if CanResolve(vRttiParameters[vIdxParam].ParamType.Handle) then
          Inc(vScore)
        else
        begin
          vScore := -1;
          Break;
        end;
      end;

      if vScore > vBestScore then
      begin
        vBestScore := vScore;
        vBestRttiMethod := vRttiMethod;
      end;
    end;
  end;

  if not Assigned(vBestRttiMethod) then
    raise EConstructorNotFound.Create(AClass);

  vRttiParameters := vBestRttiMethod.GetParameters;
  SetLength(vArgsValues, Length(vRttiParameters));

  for vIdxParam := Low(vRttiParameters) to High(vRttiParameters) do
  begin
    if vIdxParam <= High(AArgsValues) then
      vArgsValues[vIdxParam] := AArgsValues[vIdxParam]
    else
    begin
      vResolvedIntf := ResolveByGuid(
        GetTypeData(vRttiParameters[vIdxParam].ParamType.Handle)^.Guid,
        AResolveContext
      );

      TValue.Make(
        @vResolvedIntf,
        vRttiParameters[vIdxParam].ParamType.Handle,
        vArgsValues[vIdxParam]
      );
    end;
  end;

  Result := vBestRttiMethod.Invoke(AClass, vArgsValues).AsObject;
end;

function TContainer.Resolve<TInterface>: TInterface;
begin
  Result := Resolve<TInterface>([]);
end;

function TContainer.Resolve<TInterface>(
  const AArgsValues: array of TValue): TInterface;
var
  vResolveContext: TResolveContext;
begin
  vResolveContext := TResolveContext.Create;
  try
    Result := ResolveInternal<TInterface>(vResolveContext, AArgsValues);
  finally
    vResolveContext.Free;
  end;
end;

function TContainer.ResolveByGuid(
  const AGuid: TGUID;
  AResolveContext: TResolveContext
): IInterface;
var
  vRegistration: TRegistration;
  vObj: TObject;
begin
  if AResolveContext.TryGet(AGuid, Result) then
    Exit;

  if not FRegistry.TryGetValue(AGuid, vRegistration) then
    raise EDependencyNotRegistered.Create;

  vObj := CreateInstance(vRegistration.ImplClass, [], AResolveContext);
  if not Supports(vObj, AGuid, Result) then
    raise EInterfaceNotImplemented.Create(vRegistration.ImplClass, AGuid);

  AResolveContext.Add(AGuid, Result);
end;

function TContainer.ResolveInternal<TInterface>(
  AResolveContext: TResolveContext;
  const AArgsValues: array of TValue
): TInterface;
var
  vGuid: TGUID;
  vRegistration: TRegistration;
  vObj: TObject;
  vTypedIntf: TInterface;
begin
  vGuid := GetTypeData(TypeInfo(TInterface))^.Guid;

  if AResolveContext.TryGet(vGuid, IInterface(vTypedIntf)) then
    Exit(vTypedIntf);

  if not FRegistry.TryGetValue(vGuid, vRegistration) then
    raise EDependencyNotRegistered.Create;

  vObj := CreateInstance(vRegistration.ImplClass, AArgsValues, AResolveContext);

  if not Supports(vObj, vGuid, vTypedIntf) then
    raise EInterfaceNotImplemented.Create(vRegistration.ImplClass, vGuid);

  AResolveContext.Add(vGuid, IInterface(vTypedIntf));

  Result := vTypedIntf;
end;

{ TResolveContext }

procedure TResolveContext.Add(const AGuid: TGUID; const AIntf: IInterface);
begin
  FInstances.AddOrSetValue(AGuid, AIntf);
end;

constructor TResolveContext.Create;
begin
  FInstances := TDictionary<TGUID, IInterface>.Create;
end;

destructor TResolveContext.Destroy;
begin
  FInstances.Free;
  inherited;
end;

function TResolveContext.TryGet(const AGuid: TGUID;
  out AIntf: IInterface): boolean;
begin
  Result := FInstances.TryGetValue(AGuid, AIntf);
end;

initialization

finalization
  FreeAndNil(TContainer.FInstance);

end.
