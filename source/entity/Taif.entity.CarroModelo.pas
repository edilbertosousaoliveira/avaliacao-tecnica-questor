unit Taif.entity.CarroModelo;

interface

uses
  Taif.persistence.Attributes;

type

  [Table('carro_modelo')]
  TCarroModelo = class
  private
    FId: integer;
    FDescricao: string;
  public
    [Id]
    [Column('id')]
    property Id: integer read FId write FId;

    [Column('descricao')]
    property Descricao: string read FDescricao write FDescricao;
  end;

implementation

end.

