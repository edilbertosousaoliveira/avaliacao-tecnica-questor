unit DataListView;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, BasicWiew, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Grids, System.Generics.Collections, System.Rtti, Vcl.Buttons;

type
  TFrmDataListView = class(TFrmBasic)
    Panel1: TPanel;
    Panel2: TPanel;
    sgLista: TStringGrid;
    btnFechar: TBitBtn;
  private
    { Private declarations }
    procedure BindGrid<T: class>(const AList: TList<T>);
    function GetValueRttiMember(
      ARttiMember: TRttiMember;
      AInstance: Pointer
    ): TValue;
    procedure AutoSizeStringGridColumn(AGrid: TStringGrid; ACol: Integer);
    procedure AutoSizeAllColumns(AGrid: TStringGrid);
  public
    { Public declarations }
    class procedure Execute<T: class>(const ATitle: string; const AList: TList<T>);
  end;

implementation

{$R *.dfm}

uses
  System.RegularExpressions, Taif.exception.Exceptions;

{ TFrmDataListView }

procedure TFrmDataListView.AutoSizeAllColumns(AGrid: TStringGrid);
var
  vCol: Integer;
begin
  for vCol := 0 to AGrid.ColCount - 1 do
    AutoSizeStringGridColumn(AGrid, vCol);
end;

procedure TFrmDataListView.AutoSizeStringGridColumn(AGrid: TStringGrid;
  ACol: Integer);
var
  vRow: Integer;
  vMaxWidth: integer;
  vCurrentWidth: integer;
begin
  AGrid.Canvas.Font := AGrid.Font;
  vMaxWidth := 0;

  for vRow := 0 to AGrid.RowCount - 1 do
  begin
    vCurrentWidth := AGrid.Canvas.TextWidth(AGrid.Cells[ACol, vRow]);

    if vCurrentWidth > vMaxWidth then
      vMaxWidth := vCurrentWidth;
  end;

  AGrid.ColWidths[ACol] := vMaxWidth + 10;
end;

procedure TFrmDataListView.BindGrid<T>(const AList: TList<T>);
var
  vRttiCtx: TRttiContext;
  vRttiType: TRttiType;
  vRttiProps: TArray<TRttiMember>;
  vRow: integer;
  vCol: integer;
begin
  vRttiCtx := TRttiContext.Create;
  try
    vRttiType := vRttiCtx.GetType(T);

    vRttiProps := TArray<TRttiMember>(vRttiType.GetProperties);
    if (Length(vRttiProps) = 0) then
      vRttiProps := TArray<TRttiMember>(vRttiType.GetFields);

    sgLista.ColCount := Length(vRttiProps);
    sgLista.RowCount := AList.Count + 1;

    for vCol := Low(vRttiProps) to High(vRttiProps) do
    begin
      sgLista.Cells[vCol, 0] := TRegEx.Replace(
        vRttiProps[vCol].Name,
        '([a-z])([A-Z])', '$1 $2'
      );
    end;

    for vRow := 0 to AList.Count - 1 do
    begin
      for vCol := 0 to High(vRttiProps) do
      begin
        sgLista.Cells[vCol, vRow + 1] :=
          GetValueRttiMember(vRttiProps[vCol], TObject(AList[vRow])).ToString
        ;
      end;
    end;
  finally
    vRttiCtx.Free;
  end;
end;

class procedure TFrmDataListView.Execute<T>(const ATitle: string;
  const AList: TList<T>);
var
  vFrmDataListView: TFrmDataListView;
begin
  Application.CreateForm(TFrmDataListView, vFrmDataListView);
  try
    vFrmDataListView.Caption := ATitle;
    vFrmDataListView.BindGrid<T>(AList);
    vFrmDataListView.AutoSizeAllColumns(vFrmDataListView.sgLista);
    vFrmDataListView.ShowModal;
  finally
    vFrmDataListView.Free;
  end;
end;

function TFrmDataListView.GetValueRttiMember(ARttiMember: TRttiMember;
  AInstance: Pointer): TValue;
begin
  if ARttiMember is TRttiProperty then
    Result := TRttiProperty(ARttiMember).GetValue(AInstance)
  else
  if ARttiMember is TRttiField then
    Result := TRttiField(ARttiMember).GetValue(AInstance)
  else
    raise ETypeNotImplemented.Create(ARttiMember,'RttiMember');
end;

end.
