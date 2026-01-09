unit Taif.service.CarroModeloService;

interface

uses
  Taif.service.AbstractService, Taif.entity.CarroModelo,
  Taif.repository.CarroModeloRepositoryIntf, Taif.service.CarroModeloServiceIntf;

type

  TCarroModeloService = class(TAbstractService<TCarroModelo,
    ICarroModeloRepository>, ICarroModeloService)
  private
    procedure ValidateDuplicateDescricao(AEntity: TCarroModelo);
  protected
    procedure DoValidateInsert(AEntity: TCarroModelo); override;
  public
    function FindByDescricao(ADescricao: string): TCarroModelo;
  end;

implementation

uses
  System.SysUtils, System.Generics.Collections, Taif.exception.Exceptions;

{ TCarroModeloService }

procedure TCarroModeloService.DoValidateInsert(AEntity: TCarroModelo);
begin
  inherited;
  ValidateDuplicateDescricao(AEntity);
end;

function TCarroModeloService.FindByDescricao(ADescricao: string): TCarroModelo;
var
  vListaCarroModelo: TList<TCarroModelo>;
begin
  vListaCarroModelo := Repository.FindWhere('{Descricao} = :Descricao', [ADescricao]);
  try
    if vListaCarroModelo.Count > 0 then
      Result := vListaCarroModelo.First
    else
      Result := nil;
  finally
    vListaCarroModelo.Free;
  end;
end;

procedure TCarroModeloService.ValidateDuplicateDescricao(AEntity: TCarroModelo);
var
  vCarroModelo: TCarroModelo;
begin
  vCarroModelo := FindByDescricao(AEntity.Descricao);
  if vCarroModelo <> nil then
  begin
    raise EDuplicateEntryException.CreateFmt(
      'Modelo %s já cadastrado!', [AEntity.Descricao])
    ;
  end;
end;

initialization
  Container.RegisterType<ICarroModeloService, TCarroModeloService>;

end.
