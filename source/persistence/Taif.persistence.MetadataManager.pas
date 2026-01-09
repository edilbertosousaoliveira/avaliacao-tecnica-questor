unit Taif.persistence.MetadataManager;

interface

uses
  System.Rtti, System.SysUtils, System.Generics.Collections,
  Taif.persistence.Metadata;

type

  TMetadataManager = class
  private
    class var
      FRttiContext: TRttiContext;
      FMetadataEntityList: TObjectDictionary<TClass, TMetadataEntity>;

    class constructor Create;
    class destructor Destroy;

    class function BuildMetadata(AClass: TClass): TMetadataEntity; static;
  public
    class function Get(AClass: TClass): TMetadataEntity; static;
  end;

implementation

uses
  Taif.persistence.Attributes, Taif.exception.Exceptions;

{ TMetadataManager }

class constructor TMetadataManager.Create;
begin
  FMetadataEntityList := TObjectDictionary<TClass, TMetadataEntity>.Create([doOwnsValues]);
end;

class destructor TMetadataManager.Destroy;
begin
  FMetadataEntityList.Free;
end;

class function TMetadataManager.Get(AClass: TClass): TMetadataEntity;
begin
  if not FMetadataEntityList.TryGetValue(AClass, Result) then
  begin
    Result := BuildMetadata(AClass);
    FMetadataEntityList.Add(AClass, Result);
  end;
end;

class function TMetadataManager.BuildMetadata(
  AClass: TClass): TMetadataEntity;
var
  vRttiType: TRttiType;
  vRttiProperty: TRttiProperty;
  vAttribute: TCustomAttribute;
  vMetadataPropertyList: TList<TMetadataProperty>;
  vMetadataProperty: TMetadataProperty;
  vAddMetadataProperty: boolean;
begin
  Result := TMetadataEntity.Create;

  vMetadataPropertyList := TList<TMetadataProperty>.Create;
  try
    vRttiType := FRttiContext.GetType(AClass);

    // Table
    for vAttribute in vRttiType.GetAttributes do
    begin
      if vAttribute is TableAttribute then
        Result.TableName := TableAttribute(vAttribute).Name;
    end;

    if Result.TableName = '' then
      raise ETableAttributeNotFoundException.Create;

    // Properties
    for vRttiProperty in vRttiType.GetProperties do
    begin
      vMetadataProperty.Init;

      for vAttribute in vRttiProperty.GetAttributes do
      begin
        vAddMetadataProperty := false;
        if vAttribute is ColumnAttribute then
        begin
          vAddMetadataProperty := true;
          vMetadataProperty.ColumnName := ColumnAttribute(vAttribute).Name;
        end
        else
        if vAttribute is IdAttribute then
          vMetadataProperty.IsId := true;

        if (vAddMetadataProperty) then
        begin
          if (not Assigned(vMetadataProperty.RttiProperty)) then
            vMetadataProperty.RttiProperty := vRttiProperty;

          vMetadataPropertyList.Add(vMetadataProperty);
        end;
      end;

      if vMetadataProperty.IsId then
        Result.IdProperty := vMetadataProperty;
    end;

    Result.Properties := vMetadataPropertyList.ToArray;

    // SELECT fields
    Result.SelectFields := '';
    for vMetadataProperty in Result.Properties do
    begin
      Result.SelectFields := Result.SelectFields
        + vMetadataProperty.ColumnName
        + ','
      ;
    end;

    Result.SelectFields := Result.SelectFields.TrimRight([',']);
  finally
    vMetadataPropertyList.Free;
  end;
end;

end.
