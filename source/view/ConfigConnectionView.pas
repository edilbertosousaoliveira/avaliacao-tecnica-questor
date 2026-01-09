unit ConfigConnectionView;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, BasicWiew, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Buttons, FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, Data.DB, FireDAC.Comp.Client,
  Taif.connection.DatabaseType, Taif.connection.ConfigConnection;

type
  TFrmConfigConnection = class(TFrmBasic)
    Panel1: TPanel;
    Label1: TLabel;
    cbBanco: TComboBox;
    Panel2: TPanel;
    Label2: TLabel;
    edServidor: TEdit;
    edPorta: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    edBanco: TEdit;
    edUsuario: TEdit;
    Label5: TLabel;
    Label6: TLabel;
    edSenha: TEdit;
    btnConfirmar: TBitBtn;
    btnCancelar: TBitBtn;
    btTesteConexao: TButton;
    FDConnection1: TFDConnection;
    procedure btTesteConexaoClick(Sender: TObject);
    procedure btnConfirmarClick(Sender: TObject);
  private
    { Private declarations }

    function DatabaseType: TDatabaseType;
    function ConfigConnection: TConfigConnection;
    function TestConnection(AConfigConnection: TConfigConnection): boolean; overload;
    function TestConnection: boolean; overload;
  public
    { Public declarations }

    class function Execute: boolean;
  end;

implementation

{$R *.dfm}

uses
  Taif.connection.ConnectionManager, Taif.util.Messages;

procedure TFrmConfigConnection.btnConfirmarClick(Sender: TObject);
var
  vConfigConnection: TConfigConnection;
begin
  vConfigConnection := ConfigConnection;
  try
    if TestConnection(vConfigConnection) then
    begin
      vConfigConnection.Save;
      ModalResult := mrOk;
    end
  finally
    vConfigConnection.Free;
  end;
end;

procedure TFrmConfigConnection.btTesteConexaoClick(Sender: TObject);
begin
  if TestConnection then
  begin
    TMsgDlg.Information('Conectado com sucesso!');
    btnConfirmar.SetFocus;
  end;
end;

function TFrmConfigConnection.ConfigConnection: TConfigConnection;
begin
  Result := TConfigConnection.Create;
  Result.DatabaseType := DatabaseType;
  Result.Host := edServidor.Text;
  Result.Database := edBanco.Text;
  Result.User := edUsuario.Text;
  Result.Password := edSenha.Text;
  Result.Port := StrToIntDef(edPorta.Text,0);
end;

function TFrmConfigConnection.TestConnection(
  AConfigConnection: TConfigConnection): boolean;
var
  vFDConnection: TFDConnection;
begin
  vFDConnection := TConnectionManager.CreateConnection(AConfigConnection);
  try
    Result := vFDConnection.Connected;
  finally
    vFDConnection.Free;
  end;
end;

function TFrmConfigConnection.TestConnection: boolean;
var
  vConfigConnection: TConfigConnection;
begin
  vConfigConnection := ConfigConnection;
  try
    Result := TestConnection(vConfigConnection);
  finally
    vConfigConnection.Free;
  end;
end;

function TFrmConfigConnection.DatabaseType: TDatabaseType;
begin
  if cbBanco.ItemIndex = 0 then
    Result := dbPostgreSQL
  else
    Result := dbNone;
end;

class function TFrmConfigConnection.Execute: boolean;
var
  vFrmConfig: TFrmConfigConnection;
begin
  Application.CreateForm(TFrmConfigConnection, vFrmConfig);
  try
    Result := vFrmConfig.ShowModal = mrOk;
  finally
    vFrmConfig.Free;
  end;
end;

end.
