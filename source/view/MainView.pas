unit MainView;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.AppEvnts;

type
  TFrmMainView = class(TForm)
    GroupBox1: TGroupBox;
    lbEditQtdeCliente: TLabeledEdit;
    btInserirClientes: TButton;
    GroupBox2: TGroupBox;
    lbEditQtdeCarro: TLabeledEdit;
    btInserirCarros: TButton;
    GroupBox3: TGroupBox;
    btInserirVendas: TButton;
    GroupBox4: TGroupBox;
    btConsultarQtdVendaModelo: TButton;
    gbQtdVendaModeloCliente: TGroupBox;
    btVisualizarQtdVendaModeloCliente: TButton;
    GroupBox6: TGroupBox;
    btConsultarQtdClienteSemVenda: TButton;
    gbClientesSorteados: TGroupBox;
    btVisualizarClientesSorteados: TButton;
    btExcluirVendasClientesNaosorteados: TButton;
    Bevel1: TBevel;
    cbCarroModeloQtdVendaModelo: TComboBox;
    Label1: TLabel;
    cbCarroModeloQtdVendaModeloCliente: TComboBox;
    Label2: TLabel;
    ApplicationEvents: TApplicationEvents;
    procedure btInserirClientesClick(Sender: TObject);
    procedure btInserirCarrosClick(Sender: TObject);
    procedure btInserirVendasClick(Sender: TObject);
    procedure btConsultarQtdVendaModeloClick(Sender: TObject);
    procedure btVisualizarQtdVendaModeloClienteClick(Sender: TObject);
    procedure btConsultarQtdClienteSemVendaClick(Sender: TObject);
    procedure btVisualizarClientesSorteadosClick(Sender: TObject);
    procedure btExcluirVendasClientesNaosorteadosClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ApplicationEventsException(Sender: TObject; E: Exception);
  private
    { Private declarations }
    procedure LoadCtrlsCarroModelo;
  public
    { Public declarations }
  end;

var
  FrmMainView: TFrmMainView;

implementation

{$R *.dfm}

uses
  System.Generics.Collections,
  Taif.container.Container,
  Taif.service.ClienteServiceIntf, Taif.service.CarroServiceIntf,
  Taif.service.VendaServiceIntf, Taif.service.SorteioServiceIntf,
  Taif.entity.Cliente, Taif.dto.ClienteQtdVendasDto, DataListView,
  Taif.service.CarroModeloServiceIntf, Taif.entity.CarroModelo,
  Taif.util.Messages;

procedure TFrmMainView.btVisualizarClientesSorteadosClick(Sender: TObject);
var
  vSorteioService: ISorteioService;
  vLista: TList<TCliente>;
begin
  vSorteioService := Container.Resolve<ISorteioService>;
  vLista := vSorteioService.ClientesSorteados;
  try
    TFrmDataListView.Execute<TCliente>(
      gbClientesSorteados.Caption, vLista
    );
  finally
    vLista.Free;
  end;
end;

procedure TFrmMainView.ApplicationEventsException(Sender: TObject;
  E: Exception);
begin
  TMsgDlg.Error(E.Message);
end;

procedure TFrmMainView.btConsultarQtdClienteSemVendaClick(Sender: TObject);
var
  vVendaService: IVendaService;
  vQuantidade: integer;
begin
  vVendaService := Container.Resolve<IVendaService>;
  vQuantidade := vVendaService.QuantidadeClientesSemVenda;

  TMsgDlg.InformationFmt('%d clientes sem venda.', [vQuantidade]);
end;

procedure TFrmMainView.btConsultarQtdVendaModeloClick(Sender: TObject);
var
  vVendaService: IVendaService;
  vQuantidadeVendaModelo: integer;
begin
  vVendaService := Container.Resolve<IVendaService>;
  vQuantidadeVendaModelo := vVendaService.QuantidadeVendaModelo(
    cbCarroModeloQtdVendaModelo.Text
  );

  TMsgDlg.InformationFmt(
    '%d vendas do modelo %s.',
    [vQuantidadeVendaModelo, cbCarroModeloQtdVendaModelo.Text]
  );
end;

procedure TFrmMainView.btVisualizarQtdVendaModeloClienteClick(Sender: TObject);
var
  vVendaService: IVendaService;
  vLista: TList<TClienteQtdVendasDto>;
begin
  vVendaService := Container.Resolve<IVendaService>;
  vLista := vVendaService.QuantidadeVendaModeloPorCliente(
    cbCarroModeloQtdVendaModeloCliente.Text
  );
  try
    TFrmDataListView.Execute<TClienteQtdVendasDto>(
      StringReplace(
        gbQtdVendaModeloCliente.Caption,
        'modelo',
        'modelo '+cbCarroModeloQtdVendaModeloCliente.Text,
        [rfIgnoreCase]
      ),
      vLista
    );
  finally
    vLista.Free;
  end;
end;

procedure TFrmMainView.btExcluirVendasClientesNaosorteadosClick(
  Sender: TObject);
var
  vVendaService: IVendaService;
begin
  if not TMsgDlg.Confirmation('Confirma exclusão') then
    Exit;

  vVendaService := Container.Resolve<IVendaService>;
  vVendaService.DeleteVendasClientesNaoSorteados;

  TMsgDlg.Information('Exclusão concluída com sucesso.');
end;

procedure TFrmMainView.btInserirCarrosClick(Sender: TObject);
var
  vCarroService: ICarroService;
  vQuantityInserted: integer;
begin
  vCarroService := Container.Resolve<ICarroService>;
  vQuantityInserted := vCarroService.InserirDadosBD(
    StrToIntDef(lbEditQtdeCarro.Text,0)
  );

  LoadCtrlsCarroModelo;

  TMsgDlg.InformationFmt(
    '%d Carros inseridos com sucesso.',
    [vQuantityInserted]
  );
end;

procedure TFrmMainView.btInserirClientesClick(Sender: TObject);
var
  vClienteService: IClienteService;
  vQuantityInserted: integer;
begin
  vClienteService := Container.Resolve<IClienteService>;
  vQuantityInserted := vClienteService.InserirDadosBD(
    StrToIntDef(lbEditQtdeCliente.Text,0)
  );

  TMsgDlg.InformationFmt(
    '%d Clientes inseridos com sucesso.',
    [vQuantityInserted]
  );
end;

procedure TFrmMainView.btInserirVendasClick(Sender: TObject);
var
  vVendaService: IVendaService;
  vQuantityInserted: integer;
begin
  vVendaService := Container.Resolve<IVendaService>;
  vQuantityInserted := vVendaService.InserirDadosBD;

  TMsgDlg.InformationFmt(
    '%d Vendas inseridas com sucesso.',
    [vQuantityInserted]
  );
end;

procedure TFrmMainView.FormShow(Sender: TObject);
begin
  LoadCtrlsCarroModelo;
end;

procedure TFrmMainView.LoadCtrlsCarroModelo;
var
  vCarroModeloService: ICarroModeloService;
  vListaCarroModelo: TList<TCarroModelo>;
  vCarroModelo: TCarroModelo;
begin
  vCarroModeloService := Container.Resolve<ICarroModeloService>;
  vListaCarroModelo := vCarroModeloService.FindAll;
  try
    cbCarroModeloQtdVendaModelo.Items.Clear;
    cbCarroModeloQtdVendaModeloCliente.Items.Clear;
    for vCarroModelo in vListaCarroModelo do
    begin
      cbCarroModeloQtdVendaModelo.Items.Add(vCarroModelo.Descricao);
      cbCarroModeloQtdVendaModeloCliente.Items.Add(vCarroModelo.Descricao);
    end;
  finally
    vListaCarroModelo.Free;
  end;
end;

end.
