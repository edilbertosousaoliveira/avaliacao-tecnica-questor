unit Taif.connection.EntityManagerIntf;

interface

uses
  FireDAC.Comp.Client;

type

  IEntityManager = interface(IInterface )
    ['{D92FB5DD-928C-4994-848F-27433CE5081B}']

    function Connection: TFDConnection;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;

    procedure Attach(AEntity: TObject);
  end;

implementation

end.
