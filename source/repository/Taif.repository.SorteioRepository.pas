unit Taif.repository.SorteioRepository;

interface

uses
  System.Generics.Collections,
  Taif.repository.AbstractRepository, Taif.entity.Cliente,
  Taif.repository.SorteioRepositoryIntf;

type

  TSorteioRepository = class(TAbstractRepository<TObject>, ISorteioRepository)
  public
    function ClientesSorteados: TList<TCliente>;
  end;

implementation

uses
  Data.DB, System.SysUtils;

{ TSorteioRepository }

function TSorteioRepository.ClientesSorteados: TList<TCliente>;
var
  vDataSet: TDataSet;
  vCliente: TCliente;
begin
  Result := TList<TCliente>.Create;
  try
    vDataSet := OpenSQL(
      'select '+
      '  id, nome, cpf '+
      'from fn_get_clientes_sorteados()',
      [], []
    );
    try
      while not vDataSet.Eof do
      begin
        vCliente := TCliente.Create;
        AttachEntity(vCliente);

        vCliente.Id := vDataSet.FieldByName('id').AsInteger;
        vCliente.Nome := vDataSet.FieldByName('nome').AsString;
        vCliente.CPF := vDataSet.FieldByName('cpf').AsString;
        Result.Add(vCliente);

        vDataSet.Next;
      end;
    finally
      FreeAndNil(vDataSet);
    end;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

initialization
  Container.RegisterType<ISorteioRepository, TSorteioRepository>;

end.
