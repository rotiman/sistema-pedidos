object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Sistema de Pedidos de Venda'
  ClientHeight = 600
  ClientWidth = 800
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Menu = MainMenu
  Position = poScreenCenter
  WindowState = wsMaximized
  OnClose = FormClose
  OnCreate = FormCreate
  TextHeight = 13
  object pnlPrincipal: TPanel
    Left = 0
    Top = 0
    Width = 800
    Height = 581
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 581
    Width = 800
    Height = 19
    Panels = <
      item
        Width = 200
      end
      item
        Width = 150
      end
      item
        Width = 120
      end
      item
        Width = 50
      end>
  end
  object MainMenu: TMainMenu
    Left = 72
    Top = 72
    object mnuCadastros: TMenuItem
      Caption = '&Cadastros'
      object mnuClientes: TMenuItem
        Caption = '&Clientes'
        ShortCut = 16451
        OnClick = mnuClientesClick
      end
      object mnuProdutos: TMenuItem
        Caption = '&Produtos'
        ShortCut = 16464
        OnClick = mnuProdutosClick
      end
    end
    object mnuMovimentacao: TMenuItem
      Caption = '&Movimenta'#231#227'o'
      object mnuPedidos: TMenuItem
        Caption = '&Pedidos'
        ShortCut = 16471
        OnClick = mnuPedidosClick
      end
    end
    object mnuSair: TMenuItem
      Caption = 'Sair do Sistema'
      ShortCut = 32883
      OnClick = mnuSairClick
    end
  end
end
