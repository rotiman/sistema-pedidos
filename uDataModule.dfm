object dmDados: TdmDados
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 480
  Width = 640
  object FDConnection: TFDConnection
    Params.Strings = (
      'DriverID=MySQL'
      'Server=localhost'
      'Port=3306'
      'Database=pedidos_venda'
      'User_Name=root'
      'Password='
      'CharacterSet=utf8mb4')
    Connected = True
    LoginPrompt = False
    Left = 72
    Top = 56
  end
  object FDPhysMySQLDriverLink: TFDPhysMySQLDriverLink
    VendorLib = 'C:\ProjetosIA\WK\Win32\Debug\lib\libmysql.dll'
    Left = 72
    Top = 120
  end
  object qryClientes: TFDQuery
    Connection = FDConnection
    SQL.Strings = (
      'SELECT * FROM clientes ORDER BY nome')
    Left = 200
    Top = 56
  end
  object dsClientes: TDataSource
    DataSet = qryClientes
    Left = 200
    Top = 120
  end
  object qryProdutos: TFDQuery
    Connection = FDConnection
    SQL.Strings = (
      'SELECT * FROM produtos ORDER BY descricao')
    Left = 320
    Top = 56
  end
  object dsProdutos: TDataSource
    DataSet = mtProdutos
    Left = 320
    Top = 120
  end
  object mtProdutos: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 440
    Top = 56
    object mtProdutoscodigo: TIntegerField
      DisplayLabel = 'C'#195#179'digo'
      FieldName = 'codigo'
    end
    object mtProdutosdescricao: TStringField
      DisplayLabel = 'Descri'#195#167#195#163'o'
      FieldName = 'descricao'
      Size = 100
    end
    object mtProdutospreco_venda: TCurrencyField
      DisplayLabel = 'Pre'#195#167'o de Venda'
      FieldName = 'preco_venda'
      DisplayFormat = '#,##0.00'
    end
  end
  object qryPedidos: TFDQuery
    Connection = FDConnection
    Left = 200
    Top = 200
  end
  object dsPedidos: TDataSource
    DataSet = qryPedidos
    Left = 200
    Top = 264
  end
  object qryPedidosItens: TFDQuery
    Connection = FDConnection
    Left = 320
    Top = 200
  end
  object dsPedidosItens: TDataSource
    DataSet = qryPedidosItens
    Left = 320
    Top = 264
  end
  object qryAuxiliar: TFDQuery
    Connection = FDConnection
    Left = 440
    Top = 200
  end
end
