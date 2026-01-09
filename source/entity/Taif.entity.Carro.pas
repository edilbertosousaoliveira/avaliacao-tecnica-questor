unit Taif.entity.Carro;

interface

uses
  Taif.persistence.Attributes;

type

  [Table('carro')]
  TCarro = class
  private
    FId: integer;
    FNome: string;
    FCarroModeloId: integer;
    FAnoLancamento: integer;
  public
    [Id]
    [Column('id')]
    property Id: integer read FId write FId;

    [Column('nome')]
    property Nome: string read FNome write FNome;

    [Column('carro_modelo_id')]
    property CarroModeloId: integer read FCarroModeloId write FCarroModeloId;

    [Column('ano_lancamento')]
    property AnoLancamento: integer read FAnoLancamento write FAnoLancamento;
  end;

implementation

end.

