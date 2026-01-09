unit Taif.persistence.Metadata;

interface

uses
  System.Rtti, System.Generics.Collections, Data.DB;

type

  TMetadataProperty = record
  private
    FRttiProperty: TRttiProperty;
    FColumnName: string;
    FFieldType: TFieldType;
    FIsId: boolean;

    procedure SetRttiProperty(const Value: TRttiProperty);
  public
    procedure Init;

    property RttiProperty: TRttiProperty read FRttiProperty write SetRttiProperty;
    property ColumnName: string read FColumnName write FColumnName;
    property FieldType: TFieldType read FFieldType write FFieldType;
    property IsId: boolean read FIsId write FIsId;
  end;

  TMetadataEntity = class
  public
    function TryGetProperty(const APropertyName: string; out Value: TMetadataProperty): boolean;
  public
    TableName: string;
    IdProperty: TMetadataProperty;
    Properties: TArray<TMetadataProperty>;
    SelectFields: string;
  end;

implementation

uses
  System.SysUtils;

{ TMetadataProperty }

procedure TMetadataProperty.Init;
begin
  FRttiProperty := nil;
  FColumnName := '';
  FFieldType := ftUnknown;
  FIsId := false;
end;

procedure TMetadataProperty.SetRttiProperty(const Value: TRttiProperty);
begin
  FRttiProperty := Value;
  if FRttiProperty <> nil then
  begin
    if FRttiProperty.PropertyType.Handle = TypeInfo(TDateTime) then
      FFieldType := ftDateTime;
  end
  else
    FFieldType := ftUnknown;
end;

{ TMetadataEntity }

function TMetadataEntity.TryGetProperty(const APropertyName: string;
  out Value: TMetadataProperty): boolean;
var
  vMetadataProperty: TMetadataProperty;
begin
  Result := false;
  for vMetadataProperty in Properties do
  begin
    if SameText(vMetadataProperty.RttiProperty.Name, APropertyName) then
    begin
      Value := vMetadataProperty;
      Exit(true);
    end;
  end;
end;

end.

