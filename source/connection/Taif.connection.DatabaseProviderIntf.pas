unit Taif.connection.DatabaseProviderIntf;

interface

uses
  FireDAC.Comp.Client;

type

  IDatabaseProvider = interface(IInterface)
    ['{1DDC69C1-B686-42F4-B321-066B01B0CD5E}']

    procedure ConfigureConnection(AConnection: TFDConnection);
    procedure CreateDatabaseIfNotExists;
  end;

implementation

end.

