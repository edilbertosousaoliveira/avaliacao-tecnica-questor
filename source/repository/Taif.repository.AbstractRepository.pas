unit Taif.repository.AbstractRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, Data.DB,
  FireDAC.Comp.Client,
  Taif.repository.RepositoryIntf, Taif.persistence.Metadata,
  Taif.connection.EntityManagerIntf, Taif.container.Container;

type

  TAbstractRepository<TEntityClass: class, constructor> = class abstract(
    TInterfacedObject, ICrudRepository<TEntityClass>, INativeSQL)
  strict private
    _EntityManager: IEntityManager;
  private
    function MetadataEntity: TMetadataEntity;
    procedure SetParamsValue(AQuery: TFDQuery; AEntity: TObject);
    procedure FillEntityFromQuery(AEntity: TEntityClass; AQuery: TFDQuery);
    function ParseSQL(const ASQL: string): string;
  private
    { get property protected }
    function GetEntityManager: IEntityManager;
  protected
    procedure AttachEntity(AEntity: TObject);

    function OpenSQL(
      const ASQL: String;
      const AParamsValues: array of Variant;
      const AParamsTypes: array of TFieldType
    ): TDataSet;

    property EntityManager: IEntityManager read GetEntityManager;
  public
    constructor Create; overload;
    constructor Create(AEntityManager: IEntityManager); overload;

    function ExecSQLScalar(
      const ASQL: String;
      const AParams: array of Variant;
      const AParamsTypes: array of TFieldType
    ): Variant;

    function ExecSQL(
      const ASQL: String;
      const AParams: array of Variant;
      const AParamsTypes: array of TFieldType
    ): LongInt;

    procedure Insert(AEntity: TEntityClass);
    procedure Update(AEntity: TEntityClass);
    procedure Delete(AEntity: TEntityClass);

    function Find(
      const AWhere: string;
      const AWhereValues: array of Variant;
      const AOrderBy: string;
      ALimit: integer
    ): TList<TEntityClass>;

    function FindWhere(
      const AWhere: string;
      const AValues: array of Variant
    ): TList<TEntityClass>;

    function FindAll: TList<TEntityClass>;
  end;

function Container: TContainer;

implementation

uses
  System.Classes, System.Rtti, System.RegularExpressions,
  FireDAC.Stan.Param,
  Taif.persistence.Attributes, Taif.persistence.MetadataManager,
  Taif.exception.Exceptions;

function Container: TContainer;
begin
  Result := TContainer.Instance;
end;

{ TAbstractRepository<TEntityClass> }

procedure TAbstractRepository<TEntityClass>.Insert(AEntity: TEntityClass);
var
  vMetadataEntity: TMetadataEntity;
  vMetadataProperty: TMetadataProperty;
  vFields: string;
  vParams: string;
  vQuery: TFDQuery;
begin
  vMetadataEntity := MetadataEntity;

  for vMetadataProperty in vMetadataEntity.Properties do
  begin
    if not vMetadataProperty.IsId then
    begin
      vFields := vFields + vMetadataProperty.ColumnName + ',';
      vParams := vParams + ':' + vMetadataProperty.RttiProperty.Name + ',';
    end;
  end;

  vFields := vFields.TrimRight([',']);
  vParams := vParams.TrimRight([',']);

  vQuery := TFDQuery.Create(nil);
  try
    vQuery.Connection := EntityManager.Connection;
    vQuery.SQL.Text := Format(
      'INSERT INTO %s (%s) VALUES (%s) RETURNING %s',
      [vMetadataEntity.TableName, vFields, vParams,
       vMetadataEntity.IdProperty.ColumnName
      ]
    );

    SetParamsValue(vQuery, AEntity);

    vQuery.Open;
    if not vQuery.Eof then
    begin
      vMetadataEntity.IdProperty.RttiProperty.SetValue(
        TObject(AEntity),
        TValue.FromVariant(vQuery.Fields[0].Value)
      );
    end;
    vQuery.Close;
    AttachEntity(AEntity);
  finally
    vQuery.Free;
  end;
end;

function TAbstractRepository<TEntityClass>.MetadataEntity: TMetadataEntity;
begin
  Result := TMetadataManager.Get(TEntityClass);
end;

function TAbstractRepository<TEntityClass>.OpenSQL(
  const ASQL: String;
  const AParamsValues: array of Variant;
  const AParamsTypes: array of TFieldType
): TDataSet;
var
  vQuery: TFDQuery;
  vIdx: integer;
  vSetDataType: boolean;
begin
  vQuery := TFDQuery.Create(nil);
  try try
    vQuery.Connection := EntityManager.Connection;
    vQuery.SQL.Text := ASQL;

    vSetDataType := Length(AParamsValues) = Length(AParamsTypes);
    for vIdx := Low(AParamsValues) to High(AParamsValues) do
    begin
      if vSetDataType then
        vQuery.Params[vIdx].DataType := AParamsTypes[vIdx];
      vQuery.Params[vIdx].Value := AParamsValues[vIdx];
    end;

    vQuery.Open;
  except
    FreeAndNil(vQuery);
    raise;
  end;
  finally
    Result := vQuery;
  end;
end;

function TAbstractRepository<TEntityClass>.ParseSQL(
  const ASQL: string): string;
var
  vMetadataEntity: TMetadataEntity;
  vMetadataProperty: TMetadataProperty;
  vMatch: TMatch;
  vRegex: TRegEx;
  vPropName: string;
begin
  Result := ASQL;

  vMetadataEntity := MetadataEntity;
  vRegex := TRegEx.Create('\{([^\}]+)\}');

  vMatch := vRegex.Match(Result);
  while vMatch.Success do
  begin
    vPropName := vMatch.Groups[1].Value;
    if vMetadataEntity.TryGetProperty(vPropName, vMetadataProperty) then
    begin
      Result := Result.Replace(
        vMatch.Value,
        vMetadataProperty.ColumnName,
        []
      );
    end;
    vMatch := vMatch.NextMatch;
  end;
end;

procedure TAbstractRepository<TEntityClass>.SetParamsValue(AQuery: TFDQuery; AEntity: TObject);
var
  vMetadataEntity: TMetadataEntity;
  vMetadataProperty: TMetadataProperty;
  vIdx: integer;
begin
  vMetadataEntity := MetadataEntity;
  for vIdx := 0 to AQuery.Params.Count-1 do
  begin
    if vMetadataEntity.TryGetProperty(AQuery.Params[vIdx].Name, vMetadataProperty) then
    begin
      AQuery.Params[vIdx].DataType := vMetadataProperty.FieldType;
      AQuery.Params[vIdx].Value := vMetadataProperty.RttiProperty.GetValue(AEntity).AsVariant;
    end;
  end;
end;

procedure TAbstractRepository<TEntityClass>.Update(AEntity: TEntityClass);
var
  vMetadataEntity: TMetadataEntity;
  vMetadataProperty: TMetadataProperty;
  vSets: string;
  vQuery: TFDQuery;
begin
  vMetadataEntity := MetadataEntity;

  for vMetadataProperty in vMetadataEntity.Properties do
  begin
    if not vMetadataProperty.IsId then
    begin
      vSets := vSets
        + vMetadataProperty.ColumnName
        + '=:'
        + vMetadataProperty.RttiProperty.Name
        + ','
      ;
    end;
  end;

  vSets := vSets.TrimRight([',']);

  vQuery := TFDQuery.Create(nil);
  try
    vQuery.Connection := EntityManager.Connection;
    vQuery.SQL.Text := Format(
      'UPDATE %s SET %s WHERE %s = :id',
      [
        vMetadataEntity.TableName,
        vSets,
        vMetadataEntity.IdProperty.ColumnName
      ]
    );

    SetParamsValue(vQuery, AEntity);

    vQuery.ParamByName('id').Value
      := vMetadataEntity.IdProperty.RttiProperty.GetValue(TObject(AEntity)).AsVariant
    ;

    vQuery.ExecSQL;
  finally
    vQuery.Free;
  end;
end;

procedure TAbstractRepository<TEntityClass>.AttachEntity(AEntity: TObject);
begin
  EntityManager.Attach(AEntity);
end;

constructor TAbstractRepository<TEntityClass>.Create(
  AEntityManager: IEntityManager);
begin
  inherited Create;
  _EntityManager := AEntityManager;
end;

constructor TAbstractRepository<TEntityClass>.Create;
begin
  _EntityManager := nil;
end;

procedure TAbstractRepository<TEntityClass>.Delete(AEntity: TEntityClass);
var
  vMetadataEntity: TMetadataEntity;
  vQuery: TFDQuery;
begin
  vMetadataEntity := MetadataEntity;

  vQuery := TFDQuery.Create(nil);
  try
    vQuery.Connection := EntityManager.Connection;
    vQuery.SQL.Text := Format(
      'DELETE FROM %s WHERE %s = :id',
      [vMetadataEntity.TableName, vMetadataEntity.IdProperty.ColumnName]
    );

    vQuery.ParamByName('id').Value
      := vMetadataEntity.IdProperty.RttiProperty.GetValue(TObject(AEntity)).AsVariant
    ;

    vQuery.ExecSQL;
  finally
    vQuery.Free;
  end;
end;

function TAbstractRepository<TEntityClass>.ExecSQL(
  const ASQL: String;
  const AParams: array of Variant;
  const AParamsTypes: array of TFieldType
): LongInt;
begin
  Result := EntityManager.Connection.ExecSQL(
    ASQL, AParams, AParamsTypes
  );
end;

function TAbstractRepository<TEntityClass>.ExecSQLScalar(
  const ASQL: String;
  const AParams: array of Variant;
  const AParamsTypes: array of TFieldType
): Variant;
begin
  Result := EntityManager.Connection.ExecSQLScalar(
    ASQL, AParams, AParamsTypes
  );
end;

procedure TAbstractRepository<TEntityClass>.FillEntityFromQuery(
  AEntity: TEntityClass; AQuery: TFDQuery);
var
  vMetadataEntity: TMetadataEntity;
  vMetadataProperty: TMetadataProperty;
  vColumnName: string;
begin
  vMetadataEntity := MetadataEntity;

  for vMetadataProperty in vMetadataEntity.Properties do
  begin
    vColumnName := vMetadataProperty.ColumnName;

    vMetadataProperty.RttiProperty.SetValue(
      TObject(AEntity),
      TValue.FromVariant(AQuery.FieldByName(vColumnName).Value)
    );
  end;
end;

function TAbstractRepository<TEntityClass>.Find(
  const AWhere: string;
  const AWhereValues: array of Variant;
  const AOrderBy: string;
  ALimit: integer
): TList<TEntityClass>;
var
  vMetadataEntity: TMetadataEntity;
  vSQL: string;
  vQuery: TFDQuery;
  vIdx: Integer;
  vEntity: TEntityClass;
begin
  Result := TList<TEntityClass>.Create;
  try
    vMetadataEntity := MetadataEntity;

    vSQL := Format(
      'SELECT %s FROM %s',
      [vMetadataEntity.SelectFields, vMetadataEntity.TableName]
    );

    if AWhere <> '' then
      vSQL := vSQL + Format(' WHERE %s', [AWhere]);

    if AOrderBy <> '' then
      vSQL := vSQL + Format(' ORDER BY %s', [AOrderBy]);

    if ALimit > 0 then
      vSQL := vSQL + Format(' LIMIT %d', [ALimit]);

    vSQL := ParseSQL(vSQL);

    vQuery := TFDQuery.Create(nil);
    try
      vQuery.Connection := EntityManager.Connection;
      vQuery.SQL.Text := vSQL;

      if AWhere <> '' then
      begin
        for vIdx := Low(AWhereValues) to High(AWhereValues) do
          vQuery.Params[vIdx].Value := AWhereValues[vIdx];
      end;

      vQuery.Open;

      while not vQuery.Eof do
      begin
        vEntity := TEntityClass.Create;
        AttachEntity(vEntity);
        FillEntityFromQuery(vEntity, vQuery);
        Result.Add(vEntity);

        vQuery.Next;
      end;
    finally
      vQuery.Free;
    end;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

function TAbstractRepository<TEntityClass>.FindAll: TList<TEntityClass>;
begin
  Result := Find('', [], '', 0);
end;

function TAbstractRepository<TEntityClass>.FindWhere(
  const AWhere: string;
  const AValues: array of Variant
): TList<TEntityClass>;
begin
  Result := Find(AWhere, AValues, '', 0);
end;

function TAbstractRepository<TEntityClass>.GetEntityManager: IEntityManager;
begin
  if _EntityManager = nil then
    raise ERequiredField.Create('EntityManager', Self, 'GetEntityManager');
  Result := _EntityManager;
end;

end.
