unit Taif.repository.RepositoryIntf;

interface

uses
  System.Generics.Collections, Data.DB;

type

  IReadRepository<TEntityClass: class, constructor> = interface(IInterface)
    ['{ED0BFC88-D3FA-4916-BBE6-A2585F017EB6}']

    function Find(
      const AWhere: string;
      const AWhereValues: array of Variant;
      const AOrderBy: string;
      ALimit: integer
    ): TList<TEntityClass>;

    function FindWhere(const AWhere: string;
      const AValues: array of Variant): TList<TEntityClass>;
    function FindAll: TList<TEntityClass>;
  end;

  ICrudRepository<TEntityClass: class, constructor> = interface(
    IReadRepository<TEntityClass>
  )
    ['{465F8206-BF31-4ECE-9463-03EBCB6DF4BF}']

    procedure Insert(AEntity: TEntityClass);
    procedure Update(AEntity: TEntityClass);
    procedure Delete(AEntity: TEntityClass);
  end;

  INativeSQL = interface(IInterface)
    ['{1D35BE03-B86A-466B-B9D9-981411ACD34A}']

    function ExecSQLScalar(const ASQL: String; const AParams: array of Variant;
      const AParamsTypes: array of TFieldType): Variant;

    function ExecSQL(const ASQL: String; const AParams: array of Variant;
      const AParamsTypes: array of TFieldType): LongInt;
  end;

implementation

end.
