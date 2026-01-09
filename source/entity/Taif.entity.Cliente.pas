unit Taif.entity.Cliente;

interface

uses
  Taif.persistence.Attributes;

type

  [Table('cliente')]
  TCliente = class
  private
    FId: integer;
    FNome: string;
    FCpf: string;
  public
    [Id]
    [Column('id')]
    property Id: integer read FId write FId;

    [Column('nome')]
    property Nome: string read FNome write FNome;

    [Column('cpf')]
    property CPF: string read FCpf write FCpf;
  end;

implementation

end.

