unit Taif.service.AbstractService;

interface

uses
  System.SysUtils, System.Rtti, System.Generics.Collections,
  Taif.repository.RepositoryIntf, Taif.connection.EntityManagerIntf,
  Taif.service.ServiceIntf, Taif.container.Container;

type

  TAbstractService
    <TEntityClass: class, constructor;
     IRepositoryIntf: ICrudRepository<TEntityClass>
    > = class abstract(TInterfacedObject)
  strict private
    _EntityManager: IEntityManager;
    _Repository: IRepositoryIntf;
  private
    function GetEntityManager: IEntityManager;
    function GetRepository: IRepositoryIntf;
  protected
    property EntityManager: IEntityManager read GetEntityManager;
    property Repository: IRepositoryIntf read GetRepository;
  protected
    procedure DoValidateInsert(AEntity: TEntityClass); virtual;
    procedure DoBeforeInsert(AEntity: TEntityClass); virtual;
    procedure DoAfterInsert(AEntity: TEntityClass); virtual;
  public
    constructor Create; overload; virtual;
    constructor Create(
      AEntityManager: IEntityManager;
      ARepository: IRepositoryIntf
    ); overload;

    procedure Insert(AEntity: TEntityClass);
    procedure Update(AEntity: TEntityClass);
    procedure Delete(AEntity: TEntityClass);

    function FindAll: TList<TEntityClass>;
  end;

function Container: TContainer;

implementation

uses
  Taif.exception.Exceptions;

function Container: TContainer;
begin
  Result := TContainer.Instance;
end;

{ TAbstractService<TEntityClass, IRepositoryIntf> }

constructor TAbstractService<TEntityClass, IRepositoryIntf>.Create;
begin
  _EntityManager := nil;
  _Repository := nil;
end;

constructor TAbstractService<TEntityClass, IRepositoryIntf>.Create(
  AEntityManager: IEntityManager;
  ARepository: IRepositoryIntf
);
begin
  inherited Create;
  _EntityManager := AEntityManager;
  _Repository := ARepository;
end;

procedure TAbstractService<TEntityClass, IRepositoryIntf>.Delete(
  AEntity: TEntityClass);
begin
  Repository.Delete(AEntity);
end;

procedure TAbstractService<TEntityClass, IRepositoryIntf>.DoAfterInsert(
  AEntity: TEntityClass);
begin

end;

procedure TAbstractService<TEntityClass, IRepositoryIntf>.DoBeforeInsert(
  AEntity: TEntityClass);
begin

end;

procedure TAbstractService<TEntityClass, IRepositoryIntf>.DoValidateInsert(
  AEntity: TEntityClass);
begin

end;

function TAbstractService<TEntityClass, IRepositoryIntf>.FindAll: TList<TEntityClass>;
begin
  Result := Repository.FindAll;
end;

function TAbstractService<TEntityClass, IRepositoryIntf>.GetEntityManager: IEntityManager;
begin
  if _EntityManager = nil then
    raise ERequiredField.Create('EntityManager', Self, 'GetEntityManager');
  Result := _EntityManager;
end;

function TAbstractService<TEntityClass, IRepositoryIntf>.GetRepository: IRepositoryIntf;
begin
  if _Repository = nil then
    raise ERequiredField.Create('Repository', Self, 'GetRepository');
  Result := _Repository;
end;

procedure TAbstractService<TEntityClass, IRepositoryIntf>.Insert(
  AEntity: TEntityClass);
begin
  DoValidateInsert(AEntity);

  DoBeforeInsert(AEntity);
  Repository.Insert(AEntity);
  DoAfterInsert(AEntity);
end;

procedure TAbstractService<TEntityClass, IRepositoryIntf>.Update(
  AEntity: TEntityClass);
begin
  Repository.Update(AEntity);
end;

end.
