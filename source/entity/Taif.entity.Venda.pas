unit Taif.entity.Venda;

interface

uses
  System.Generics.Collections,
  Taif.persistence.Attributes;

type

  TVendaItem = class;

  [Table('venda')]
  TVenda = class
  private
    FId: integer;
    FClienteId: integer;
    FDataHora: TDateTime;
    FListaVendaItem: TList<TVendaItem>;

    function GetListaVendaItem: TList<TVendaItem>;
  public
    constructor Create;
    destructor Destroy; override;
  public
    [Id]
    [Column('id')]
    property Id: integer read FId write FId;

    [Column('cliente_id')]
    property ClienteId: integer read FClienteId write FClienteId;

    [Column('data_hora')]
    property DataHora: TDateTime read FDataHora write FDataHora;

    property ListaVendaItem: TList<TVendaItem> read GetListaVendaItem;
  end;


  [Table('venda_item')]
  TVendaItem = class
  private
    FId: integer;
    FVendaId: integer;
    FCarroId: integer;
  public
    [Id]
    [Column('id')]
    property Id: integer read FId write FId;

    [Column('venda_id')]
    property VendaId: integer read FVendaId write FVendaId;

    [Column('carro_id')]
    property CarroId: integer read FCarroId write FCarroId;
  end;

implementation

uses
  System.SysUtils;

{ TVenda }

constructor TVenda.Create;
begin
  FListaVendaItem := nil;
end;

destructor TVenda.Destroy;
begin
  if Assigned(FListaVendaItem) then
    FreeAndNil(FListaVendaItem);
  inherited;
end;

function TVenda.GetListaVendaItem: TList<TVendaItem>;
begin
  if not Assigned(FListaVendaItem) then
    FListaVendaItem := TList<TVendaItem>.Create;
  Result := FListaVendaItem;
end;

end.

