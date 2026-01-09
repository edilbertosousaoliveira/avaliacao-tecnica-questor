object FrmMainView: TFrmMainView
  Left = 0
  Top = 0
  Caption = 'Taif'
  ClientHeight = 343
  ClientWidth = 507
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Bevel1: TBevel
    Left = 8
    Top = 157
    Width = 491
    Height = 8
    Shape = bsTopLine
  end
  object GroupBox1: TGroupBox
    Left = 8
    Top = 8
    Width = 193
    Height = 73
    Caption = 'Clientes'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    object lbEditQtdeCliente: TLabeledEdit
      Left = 8
      Top = 40
      Width = 73
      Height = 21
      EditLabel.Width = 65
      EditLabel.Height = 13
      EditLabel.Caption = 'Quantidade'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      NumbersOnly = True
      ParentFont = False
      TabOrder = 0
      Text = '5'
    end
    object btInserirClientes: TButton
      Left = 87
      Top = 37
      Width = 98
      Height = 25
      Caption = 'Inserir'
      TabOrder = 1
      OnClick = btInserirClientesClick
    end
  end
  object GroupBox2: TGroupBox
    Left = 209
    Top = 8
    Width = 193
    Height = 73
    Caption = 'Carros'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    object lbEditQtdeCarro: TLabeledEdit
      Left = 8
      Top = 40
      Width = 73
      Height = 21
      EditLabel.Width = 65
      EditLabel.Height = 13
      EditLabel.Caption = 'Quantidade'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      NumbersOnly = True
      ParentFont = False
      TabOrder = 0
      Text = '5'
    end
    object btInserirCarros: TButton
      Left = 87
      Top = 37
      Width = 98
      Height = 25
      Caption = 'Inserir'
      TabOrder = 1
      OnClick = btInserirCarrosClick
    end
  end
  object GroupBox3: TGroupBox
    Left = 8
    Top = 89
    Width = 491
    Height = 52
    Caption = 'Vendas'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
    object btInserirVendas: TButton
      Left = 8
      Top = 16
      Width = 269
      Height = 25
      Caption = 'Inserir para os 5 '#250'ltimos clientes cadastrados'
      TabOrder = 0
      OnClick = btInserirVendasClick
    end
    object btExcluirVendasClientesNaosorteados: TButton
      Left = 282
      Top = 16
      Width = 201
      Height = 25
      Caption = 'Excluir dos clientes n'#227'o sorteados'
      TabOrder = 1
      OnClick = btExcluirVendasClientesNaosorteadosClick
    end
  end
  object GroupBox4: TGroupBox
    Left = 10
    Top = 173
    Width = 273
    Height = 73
    Caption = 'Quantidade de vendas do modelo'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 3
    object Label1: TLabel
      Left = 8
      Top = 24
      Width = 91
      Height = 13
      Caption = 'Modelo do carro'
    end
    object btConsultarQtdVendaModelo: TButton
      Left = 127
      Top = 37
      Width = 98
      Height = 25
      Caption = 'Consultar'
      TabOrder = 1
      OnClick = btConsultarQtdVendaModeloClick
    end
    object cbCarroModeloQtdVendaModelo: TComboBox
      Left = 8
      Top = 40
      Width = 113
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      Text = 'Marea'
    end
  end
  object gbQtdVendaModeloCliente: TGroupBox
    Left = 10
    Top = 262
    Width = 273
    Height = 73
    Caption = 'Quantidade de vendas do modelo por cliente'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 5
    object Label2: TLabel
      Left = 8
      Top = 24
      Width = 91
      Height = 13
      Caption = 'Modelo do carro'
    end
    object btVisualizarQtdVendaModeloCliente: TButton
      Left = 127
      Top = 37
      Width = 98
      Height = 25
      Caption = 'Visualizar'
      TabOrder = 1
      OnClick = btVisualizarQtdVendaModeloClienteClick
    end
    object cbCarroModeloQtdVendaModeloCliente: TComboBox
      Left = 8
      Top = 40
      Width = 113
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      Text = 'Marea'
    end
  end
  object GroupBox6: TGroupBox
    Left = 291
    Top = 173
    Width = 210
    Height = 75
    Caption = 'Quantidade de clientes sem venda'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 4
    object btConsultarQtdClienteSemVenda: TButton
      Left = 8
      Top = 37
      Width = 98
      Height = 25
      Caption = 'Consultar'
      TabOrder = 0
      OnClick = btConsultarQtdClienteSemVendaClick
    end
  end
  object gbClientesSorteados: TGroupBox
    Left = 291
    Top = 262
    Width = 210
    Height = 75
    Caption = 'Clientes sorteados'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 6
    object btVisualizarClientesSorteados: TButton
      Left = 8
      Top = 37
      Width = 98
      Height = 25
      Caption = 'Visualizar'
      TabOrder = 0
      OnClick = btVisualizarClientesSorteadosClick
    end
  end
  object ApplicationEvents: TApplicationEvents
    OnException = ApplicationEventsException
    Left = 432
    Top = 16
  end
end
