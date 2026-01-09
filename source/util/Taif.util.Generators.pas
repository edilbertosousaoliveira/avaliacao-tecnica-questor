unit Taif.util.Generators;

interface

type

  TNameGeneratorUtil = class
  private
    class function RandomName(ANames: array of string): string; static;
  public
    class function PersonName: string; static;
    class function CarModelYear: string; static;
  end;

  TCPFGeneratorUtil = class
  private
    class function CalculateDigit(const ABase: string): integer; static;
    class function GenerateBaseCPF: string; static;
  public
    class function Generate(AMasked: boolean): string; static;
  end;

implementation

uses
  System.SysUtils;

{ TNameGeneratorUtil }

class function TNameGeneratorUtil.RandomName(ANames: array of string): string;
begin
  Result := ANames[Random(Length(ANames))];
end;

class function TNameGeneratorUtil.CarModelYear: string;
const
  MODELS: array[0..20] of string = (
    'Marea', 'Gol', 'Uno', 'Onix', 'Ka',
    'Corsa', 'Palio', 'Fox', 'Sandero', 'HB20',
    'Corolla', 'Mustang', 'Camaro', 'Golf', 'Civic',
    'Renegade', 'Compass', 'Hilux', 'Ranger', 'Amarok',
    'Frontier'
  );

  YEARS: array[0..20] of string = (
    '2021', '1980', '1984', '2012', '1997',
    '1994', '1996', '2003', '2007', '2012',
    '1966', '1964', '1966', '1974', '1972',
    '2014', '2006', '1968', '1983', '2010',
    '1997'
  );
begin
  Result := RandomName(MODELS) + ' ' + RandomName(YEARS);
end;

class function TNameGeneratorUtil.PersonName: string;
const
  NAMES: array[0..29] of string = (
    'João', 'Pedro', 'Lucas', 'Mateus', 'Gabriel',
    'Rafael', 'Daniel', 'Bruno', 'André', 'Felipe',
    'Carlos', 'Eduardo', 'Thiago', 'Diego', 'Leonardo',
    'Maria', 'Ana', 'Beatriz', 'Carla', 'Juliana',
    'Fernanda', 'Patrícia', 'Camila', 'Larissa', 'Renata',
    'Paula', 'Aline', 'Daniela', 'Mariana', 'Natália'
  );

  LASTNAME: array[0..19] of string = (
    'Silva', 'Santos', 'Oliveira', 'Pereira', 'Costa',
    'Rodrigues', 'Alves', 'Lima', 'Gomes', 'Ribeiro',
    'Martins', 'Araújo', 'Barbosa', 'Rocha', 'Nascimento',
    'Teixeira', 'Fernandes', 'Azevedo', 'Monteiro', 'Freitas'
  );
var
  vTwoLastName: string;
begin
  Result := RandomName(NAMES) + ' ' + RandomName(LASTNAME);

  // 50% de chance de segundo sobrenome
  if Random(2) = 1 then
  begin
    vTwoLastName := RandomName(LASTNAME);
    if vTwoLastName <> Result.Split([' '])[1] then
      Result := Result + ' ' + vTwoLastName;
  end;
end;

{ TCPFGeneratorUtil }

class function TCPFGeneratorUtil.CalculateDigit(const ABase: string): integer;
var
  vSum: integer;
  vWeight: integer;
  vIdx: Integer;
begin
  vSum := 0;
  vWeight := Length(ABase) + 1;

  for vIdx := 1 to Length(ABase) do
  begin
    vSum := vSum + StrToInt(ABase[vIdx]) * vWeight;
    Dec(vWeight);
  end;

  Result := 11 - (vSum mod 11);
  if Result >= 10 then
    Result := 0;
end;

class function TCPFGeneratorUtil.Generate(AMasked: boolean): string;
var
  vBase: string;
  vDig1: integer;
  vDig2: integer;
begin
  vBase := GenerateBaseCPF;

  vDig1 := CalculateDigit(vBase);
  vDig2 := CalculateDigit(vBase + IntToStr(vDig1));

  Result := vBase + IntToStr(vDig1) + IntToStr(vDig2);

  if AMasked then
  begin
    Result :=
      Copy(Result, 1, 3) + '.' +
      Copy(Result, 4, 3) + '.' +
      Copy(Result, 7, 3) + '-' +
      Copy(Result, 10, 2)
    ;
  end;
end;

class function TCPFGeneratorUtil.GenerateBaseCPF: string;
var
  vIdx: Integer;
begin
  Result := '';
  for vIdx := 1 to 9 do
    Result := Result + IntToStr(Random(10));
end;

initialization
  Randomize;

end.
