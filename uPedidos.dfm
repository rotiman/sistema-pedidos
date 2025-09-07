object frmPedidos: TfrmPedidos
  Left = 0
  Top = 0
  Caption = 'Pedidos de Venda'
  ClientHeight = 600
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 13
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 120
    Align = alTop
    BevelOuter = bvLowered
    TabOrder = 0
    object lblCodigoCliente: TLabel
      Left = 16
      Top = 16
      Width = 73
      Height = 13
      Caption = 'C'#243'digo Cliente:'
    end
    object lblNomeCliente: TLabel
      Left = 136
      Top = 16
      Width = 67
      Height = 13
      Caption = 'Nome Cliente:'
    end
    object lblNumeroPedido: TLabel
      Left = 16
      Top = 56
      Width = 76
      Height = 13
      Caption = 'N'#250'mero Pedido:'
    end
    object lblDataEmissao: TLabel
      Left = 136
      Top = 56
      Width = 68
      Height = 13
      Caption = 'Data Emiss'#227'o:'
    end
    object edtCodigoCliente: TEdit
      Left = 16
      Top = 32
      Width = 100
      Height = 21
      TabOrder = 0
      OnExit = edtCodigoClienteExit
    end
    object edtNomeCliente: TEdit
      Left = 136
      Top = 32
      Width = 300
      Height = 21
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 1
    end
    object edtNumeroPedido: TEdit
      Left = 16
      Top = 72
      Width = 100
      Height = 21
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 2
    end
    object edtDataEmissao: TEdit
      Left = 136
      Top = 72
      Width = 100
      Height = 21
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 3
    end
    object btnNovoPedido: TButton
      Left = 456
      Top = 30
      Width = 100
      Height = 25
      Caption = 'Novo Pedido'
      TabOrder = 4
      OnClick = btnNovoPedidoClick
    end
    object btnCarregarPedido: TButton
      Left = 456
      Top = 60
      Width = 100
      Height = 25
      Caption = 'Carregar Pedido'
      TabOrder = 5
      OnClick = btnCarregarPedidoClick
    end
    object btnCancelarPedido: TButton
      Left = 570
      Top = 60
      Width = 100
      Height = 25
      Caption = 'Cancelar Pedido'
      TabOrder = 6
      OnClick = btnCancelarPedidoClick
    end
    object btnLimpar: TButton
      Left = 570
      Top = 30
      Width = 100
      Height = 25
      Caption = 'Limpar'
      TabOrder = 7
      OnClick = btnLimparClick
    end
  end
  object pnlClient: TPanel
    Left = 0
    Top = 120
    Width = 900
    Height = 400
    Align = alClient
    BevelOuter = bvLowered
    TabOrder = 1
    object pnlItens: TPanel
      Left = 1
      Top = 1
      Width = 898
      Height = 80
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lblCodigoProduto: TLabel
        Left = 16
        Top = 8
        Width = 78
        Height = 13
        Caption = 'C'#243'digo Produto:'
      end
      object lblDescricaoProduto: TLabel
        Left = 136
        Top = 8
        Width = 106
        Height = 13
        Caption = 'Descri'#231#227'o do Produto:'
      end
      object lblQuantidade: TLabel
        Left = 456
        Top = 8
        Width = 60
        Height = 13
        Caption = 'Quantidade:'
      end
      object lblValorUnitario: TLabel
        Left = 576
        Top = 8
        Width = 68
        Height = 13
        Caption = 'Valor Unit'#225'rio:'
      end
      object edtCodigoProduto: TEdit
        Left = 16
        Top = 24
        Width = 100
        Height = 21
        TabOrder = 0
        OnExit = edtCodigoProdutoExit
      end
      object edtDescricaoProduto: TEdit
        Left = 136
        Top = 24
        Width = 300
        Height = 21
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 1
      end
      object edtQuantidade: TEdit
        Left = 456
        Top = 24
        Width = 100
        Height = 21
        Alignment = taRightJustify
        TabOrder = 2
      end
      object edtValorUnitario: TEdit
        Left = 576
        Top = 24
        Width = 100
        Height = 21
        Alignment = taRightJustify
        TabOrder = 3
      end
      object btnInserirItem: TButton
        Left = 696
        Top = 22
        Width = 100
        Height = 25
        Caption = 'Inserir Item'
        TabOrder = 4
        OnClick = btnInserirItemClick
      end
    end
    object grdItens: TDBGrid
      Left = 1
      Top = 81
      Width = 898
      Height = 318
      Align = alClient
      DataSource = dsItens
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDblClick = grdItensDblClick
      OnKeyDown = grdItensKeyDown
      Columns = <
        item
          Alignment = taCenter
          Expanded = False
          FieldName = 'codigo_produto'
          Title.Alignment = taCenter
          Title.Caption = 'C'#243'digo'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'descricao_produto'
          Title.Caption = 'Descri'#231#227'o'
          Width = 300
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'quantidade'
          Title.Alignment = taCenter
          Title.Caption = 'Quantidade'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'valor_unitario'
          Title.Alignment = taCenter
          Title.Caption = 'Vlr. Unit'#225'rio'
          Width = 120
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'valor_total'
          Title.Alignment = taCenter
          Title.Caption = 'Vlr. Total'
          Width = 120
          Visible = True
        end>
    end
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 520
    Width = 900
    Height = 80
    Align = alBottom
    BevelOuter = bvLowered
    TabOrder = 2
    object pnlRodape: TPanel
      Left = 1
      Top = 1
      Width = 898
      Height = 78
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object lblTotalPedido: TLabel
        Left = 16
        Top = 16
        Width = 90
        Height = 13
        Caption = 'Total do Pedido:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblValorTotal: TLabel
        Left = 16
        Top = 32
        Width = 49
        Height = 16
        Caption = 'R$ 0,00'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlue
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object btnGravarPedido: TButton
        Left = 696
        Top = 16
        Width = 120
        Height = 35
        Caption = 'Gravar Pedido'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = btnGravarPedidoClick
      end
    end
  end
  object dsItens: TDataSource
    DataSet = mtItens
    Left = 824
    Top = 200
  end
  object mtItens: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 824
    Top = 248
    object mtItenscodigo_produto: TIntegerField
      FieldName = 'codigo_produto'
    end
    object mtItensdescricao_produto: TStringField
      FieldName = 'descricao_produto'
      Size = 100
    end
    object mtItensquantidade: TCurrencyField
      FieldName = 'quantidade'
      DisplayFormat = '#,##0.000'
    end
    object mtItensvalor_unitario: TCurrencyField
      FieldName = 'valor_unitario'
      DisplayFormat = '#,##0.00'
    end
    object mtItensvalor_total: TCurrencyField
      FieldName = 'valor_total'
      DisplayFormat = '#,##0.00'
    end
  end
end
