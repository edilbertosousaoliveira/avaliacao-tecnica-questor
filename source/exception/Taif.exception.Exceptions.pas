unit Taif.exception.Exceptions;

interface

uses
  System.SysUtils, System.Classes,
  Taif.connection.DatabaseType;

type

  EValidation = class(Exception);

  ERequiredField = class(EValidation)
  private
    class function BuildMessage(
      const AFieldName: string;
      const AClass: TClass;
      const AMethodName: string
    ): string; static;
  public
    constructor Create(
      const AFieldName: string;
      const AClass: TClass;
      const AMethodName: string
    ); overload;

    constructor Create(
      const AFieldName: string;
      const ASender: TObject;
      const AMethodName: string
    ); overload;
  end;

  EDuplicateEntryException = class(EValidation);

  EUnsupportedDatabaseException = class(Exception)
  public
    constructor Create(const AType: TDatabaseType);
  end;

  EUpdateScriptError = class(Exception)
  public
    constructor Create(AVersion: integer);
  end;

  ETypeNotImplemented = class(Exception)
  public
    constructor Create(AObject: TObject; const ATypeNameIfObjectNil: string);
  end;

  ETableAttributeNotFoundException = class(Exception)
  public
    constructor Create;
  end;

  EConstructorNotFound = class(Exception)
  public
    constructor Create(AClass: TClass);
  end;

  EDependencyNotRegistered = class(Exception)
  public
    constructor Create;
  end;

  EInterfaceNotImplemented = class(Exception)
  public
    constructor Create(AClass: TClass; AGUID: TGUID);
  end;

implementation

uses
  System.TypInfo;

{ ERequiredField }

class function ERequiredField.BuildMessage(
  const AFieldName: string;
  const AClass: TClass;
  const AMethodName: string
): string;
var
  vContext: string;
begin
  vContext := '';

  if Assigned(AClass) then
    vContext := AClass.ClassName;

  if (vContext <> '') and (AMethodName <> '') then
    vContext := vContext + '.' + AMethodName;

  if vContext <> '' then
    vContext := vContext + ': ';

  Result := vContext + Format('%s não informado.',[AFieldName]);
end;

constructor ERequiredField.Create(
  const AFieldName: string;
  const AClass: TClass;
  const AMethodName: string
);
begin
  inherited Create(BuildMessage(AFieldName, AClass, AMethodName));
end;

constructor ERequiredField.Create(
  const AFieldName: string;
  const ASender: TObject;
  const AMethodName: string
);
var
  vClass: TClass;
begin
  if Assigned(ASender) then
    vClass := ASender.ClassType
  else
    vClass := nil;

  Create(AFieldName, vClass, AMethodName);
end;

{ EUnsupportedDatabaseException }

constructor EUnsupportedDatabaseException.Create(const AType: TDatabaseType);
begin
  inherited CreateFmt('%s não suportado.', [AType.Name]);
end;

{ EUpdateScriptError }

constructor EUpdateScriptError.Create(AVersion: integer);
begin
  inherited CreateFmt('Erro na execução do script de atualização %d.', [AVersion]);
end;

{ ETypeNotImplemented }

constructor ETypeNotImplemented.Create(AObject: TObject;
  const ATypeNameIfObjectNil: string);
var
  vTypeName: string;
begin
  if Assigned(AObject) then
    vTypeName := AObject.ClassType.ClassName
  else
  begin
    if ATypeNameIfObjectNil.IsEmpty then
      vTypeName := 'ClassType(AObject nil)'
    else
      vTypeName := ATypeNameIfObjectNil;
  end;

  inherited CreateFmt('%s não implementado.', [vTypeName]);
end;

{ ETableAttributeNotFoundException }

constructor ETableAttributeNotFoundException.Create;
begin
  inherited Create('TableAttribute não encontrado.');
end;

{ EConstructorNotFound }

constructor EConstructorNotFound.Create(AClass: TClass);
begin
  inherited CreateFmt(
    'Nenhum construtor compatível encontrado para %s.', [AClass.ClassName])
  ;
end;

{ EDependencyNotRegistered }

constructor EDependencyNotRegistered.Create;
begin
  inherited Create('Dependência não registrada.');
end;

{ EInterfaceNotImplemented }

constructor EInterfaceNotImplemented.Create(
  AClass: TClass; AGUID: TGUID
);
begin
  inherited CreateFmt(
    '%s não implementa a interface de GUID %s.',
    [AClass.ClassName, GUIDToString(AGUID)]
  );
end;

end.
