unit Taif.service.ServiceIntf;

interface

uses
  System.Generics.Collections;

type

  IReadService<TEntityClass: class, constructor> = interface(IInterface)
    ['{97A543EC-AC4B-45D0-86CB-EE3E8A73A126}']

    function FindAll: TList<TEntityClass>;
  end;

  ICrudService<TEntityClass: class, constructor> = interface(
    IReadService<TEntityClass>
  )
    ['{634AB8D8-7AC2-4859-9C5D-7B2433E73BFB}']

    procedure Insert(AEntity: TEntityClass);
    procedure Update(AEntity: TEntityClass);
    procedure Delete(AEntity: TEntityClass);
  end;

implementation

end.
