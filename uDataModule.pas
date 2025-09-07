unit uDataModule;

interface

uses
  System.SysUtils, System.Classes, Data.DB, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.MySQL,
  FireDAC.Phys.MySQLDef, FireDAC.VCLUI.Wait, FireDAC.Comp.Client,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Comp.DataSet, Data.FMTBcd, System.IniFiles, DependencyManager;

type
  TdmDados = class(TDataModule)
    FDConnection: TFDConnection;
    FDPhysMySQLDriverLink: TFDPhysMySQLDriverLink;
    qryClientes: TFDQuery;
    dsClientes: TDataSource;
    qryProdutos: TFDQuery;
    dsProdutos: TDataSource;
    mtProdutos: TFDMemTable;
    qryPedidos: TFDQuery;
    dsPedidos: TDataSource;
    qryPedidosItens: TFDQuery;
    dsPedidosItens: TDataSource;
    qryAuxiliar: TFDQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    FDependencyManager: TDependencyManager;
    
    procedure ConfigurarConexao;
    procedure ConectarBanco;
    procedure InicializarDependencias;
    procedure FinalizarDependencias;
    procedure ConfigurarQueryClientes;
    procedure ConfigurarQueryProdutos;
    procedure ConfigurarMemTableProdutos;
    procedure ConfigurarQueryPedidos;
    procedure ConfigurarQueryPedidosItens;
    procedure ConfigurarQueryAuxiliar;
    
  public
    procedure PesquisarClientes(const ACodigo: string = ''; const ANome: string = '');
    procedure CarregarTodosClientes;
    procedure PesquisarProdutos(const ACodigo: string = ''; const ADescricao: string = '');
    procedure CarregarTodosProdutos;
    
    // Métodos para pedidos
    procedure CarregarPedido(ANumeroPedido: Integer);
    procedure CarregarItensPedido(ANumeroPedido: Integer);
    function ObterProximoNumeroPedido: Integer;
    function PedidoExiste(ANumeroPedido: Integer): Boolean;
    
    // Propriedades para acesso às dependências
    property DependencyManager: TDependencyManager read FDependencyManager;
  end;

var
  dmDados: TdmDados;

implementation

uses
  Vcl.Forms, Vcl.Dialogs, Winapi.Windows;

{$R *.dfm}

procedure TdmDados.DataModuleCreate(Sender: TObject);
begin
  try
    ConfigurarConexao;
    ConectarBanco;
    ConfigurarQueryClientes;
    ConfigurarQueryProdutos;
    ConfigurarMemTableProdutos;
    ConfigurarQueryPedidos;
    ConfigurarQueryPedidosItens;
    ConfigurarQueryAuxiliar;
    InicializarDependencias;
  except
    on E: Exception do
    begin
      ShowMessage('Erro ao inicializar DataModule: ' + E.Message);
      raise;
    end;
  end;
end;

procedure TdmDados.DataModuleDestroy(Sender: TObject);
begin
  try
    FinalizarDependencias;
    
    if Assigned(qryClientes) and qryClientes.Active then
      qryClientes.Close;
      
    if Assigned(qryProdutos) and qryProdutos.Active then
      qryProdutos.Close;
      
    if Assigned(mtProdutos) and mtProdutos.Active then
      mtProdutos.Close;
      
    if Assigned(qryPedidos) and qryPedidos.Active then
      qryPedidos.Close;
      
    if Assigned(qryPedidosItens) and qryPedidosItens.Active then
      qryPedidosItens.Close;
      
    if Assigned(qryAuxiliar) and qryAuxiliar.Active then
      qryAuxiliar.Close;
      
    if Assigned(FDConnection) and FDConnection.Connected then
      FDConnection.Connected := False;
  except
    on E: Exception do
      // Log do erro, mas não propaga exceção no destructor
      OutputDebugString(PChar('Erro ao finalizar DataModule: ' + E.Message));
  end;
end;

procedure TdmDados.ConfigurarConexao;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  // Caminho do arquivo de configuração
  ConfigPath := ExtractFilePath(Application.ExeName) + 'database.ini';
  
  if not FileExists(ConfigPath) then
    raise Exception.Create('Arquivo de configuração não encontrado: ' + ConfigPath);

  IniFile := TIniFile.Create(ConfigPath);
  try
    // Configurações básicas de conexão
    FDConnection.Params.Clear;
    FDConnection.Params.Add('DriverID=MySQL');
    FDConnection.Params.Add('Server=' + IniFile.ReadString('DATABASE', 'Server', 'localhost'));
    FDConnection.Params.Add('Port=' + IniFile.ReadString('DATABASE', 'Port', '3306'));
    FDConnection.Params.Add('Database=' + IniFile.ReadString('DATABASE', 'Database', 'pedidos_venda'));
    FDConnection.Params.Add('User_Name=' + IniFile.ReadString('DATABASE', 'Username', 'root'));
    FDConnection.Params.Add('Password=' + IniFile.ReadString('DATABASE', 'Password', ''));
    
    // Configurar biblioteca MySQL
    FDPhysMySQLDriverLink.VendorLib := ExtractFilePath(Application.ExeName) + 
                                       IniFile.ReadString('DATABASE', 'VendorLib', 'lib\libmysql.dll');
    
    // Parâmetros de conexão adicionais
    FDConnection.Params.Add('CharacterSet=' + IniFile.ReadString('CONNECTION_PARAMS', 'CharacterSet', 'utf8mb4'));
    FDConnection.Params.Add('LoginTimeout=' + IniFile.ReadString('CONNECTION_PARAMS', 'ConnectionTimeout', '30'));

  finally
    IniFile.Free;
  end;
end;

procedure TdmDados.ConectarBanco;
begin
  try
    FDConnection.Connected := True;
  except
    on E: Exception do
    begin
      raise Exception.Create('Erro ao conectar com o banco de dados: ' + E.Message);
    end;
  end;
end;

procedure TdmDados.InicializarDependencias;
begin
  try
    // Obter instância singleton do DependencyManager
    FDependencyManager := TDependencyManager.GetInstance;
    
    // Inicializar dependências com a conexão ativa
    FDependencyManager.InicializarDependencias(FDConnection);
  except
    on E: Exception do
      raise Exception.Create('Erro ao inicializar dependências: ' + E.Message);
  end;
end;

procedure TdmDados.FinalizarDependencias;
begin
  if Assigned(FDependencyManager) then
  begin
    FDependencyManager.FinalizarDependencias;
    FDependencyManager := nil; // Remove referência, mas não libera singleton
  end;
end;

procedure TdmDados.ConfigurarQueryClientes;
begin
  qryClientes.Connection := FDConnection;
end;

procedure TdmDados.ConfigurarQueryProdutos;
begin
  qryProdutos.Connection := FDConnection;
end;

procedure TdmDados.ConfigurarMemTableProdutos;
begin
  // Criar estrutura da tabela em memória
  if not mtProdutos.Active then
  begin
    mtProdutos.FieldDefs.Clear;
    mtProdutos.FieldDefs.Add('codigo', ftInteger);
    mtProdutos.FieldDefs.Add('descricao', ftString, 100);
    mtProdutos.FieldDefs.Add('preco_venda', ftCurrency);
    mtProdutos.CreateDataSet;
  end;
end;

procedure TdmDados.CarregarTodosClientes;
begin
  try
    qryClientes.Close;
    qryClientes.SQL.Clear;
    qryClientes.SQL.Add('SELECT codigo, nome, cidade, uf FROM clientes ORDER BY nome');
    qryClientes.Open;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar clientes: ' + E.Message);
  end;
end;

procedure TdmDados.PesquisarClientes(const ACodigo: string = ''; const ANome: string = '');
var
  SQL: string;
  CodigoLimpo, NomeLimpo: string;
begin
  try
    CodigoLimpo := Trim(ACodigo);
    NomeLimpo := Trim(ANome);
    
    qryClientes.Close;
    qryClientes.SQL.Clear;
    
    SQL := 'SELECT codigo, nome, cidade, uf FROM clientes WHERE 1=1';
    
    if CodigoLimpo <> '' then
      SQL := SQL + ' AND codigo = :codigo';
      
    if NomeLimpo <> '' then
      SQL := SQL + ' AND nome LIKE :nome';
      
    SQL := SQL + ' ORDER BY nome';
    
    qryClientes.SQL.Add(SQL);
    
    if CodigoLimpo <> '' then
      qryClientes.ParamByName('codigo').AsInteger := StrToIntDef(CodigoLimpo, 0);
      
    if NomeLimpo <> '' then
      qryClientes.ParamByName('nome').AsString := '%' + NomeLimpo + '%';
      
    qryClientes.Open;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar clientes: ' + E.Message);
  end;
end;

procedure TdmDados.CarregarTodosProdutos;
begin
  try
    qryProdutos.Close;
    qryProdutos.SQL.Clear;
    qryProdutos.SQL.Add('SELECT codigo, descricao, preco_venda FROM produtos ORDER BY descricao');
    qryProdutos.Open;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar produtos: ' + E.Message);
  end;
end;

procedure TdmDados.PesquisarProdutos(const ACodigo: string = ''; const ADescricao: string = '');
var
  SQL: string;
  CodigoLimpo, DescricaoLimpa: string;
begin
  try
    CodigoLimpo := Trim(ACodigo);
    DescricaoLimpa := Trim(ADescricao);
    
    qryProdutos.Close;
    qryProdutos.SQL.Clear;
    
    SQL := 'SELECT codigo, descricao, preco_venda FROM produtos WHERE 1=1';
    
    if CodigoLimpo <> '' then
      SQL := SQL + ' AND codigo = :codigo';
      
    if DescricaoLimpa <> '' then
      SQL := SQL + ' AND descricao LIKE :descricao';
      
    SQL := SQL + ' ORDER BY descricao';
    
    qryProdutos.SQL.Add(SQL);
    
    if CodigoLimpo <> '' then
      qryProdutos.ParamByName('codigo').AsInteger := StrToIntDef(CodigoLimpo, 0);
      
    if DescricaoLimpa <> '' then
      qryProdutos.ParamByName('descricao').AsString := '%' + DescricaoLimpa + '%';
      
    qryProdutos.Open;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar produtos: ' + E.Message);
  end;
end;

procedure TdmDados.ConfigurarQueryPedidos;
begin
  qryPedidos.Connection := FDConnection;
end;

procedure TdmDados.ConfigurarQueryPedidosItens;
begin
  qryPedidosItens.Connection := FDConnection;
end;

procedure TdmDados.ConfigurarQueryAuxiliar;
begin
  qryAuxiliar.Connection := FDConnection;
end;

procedure TdmDados.CarregarPedido(ANumeroPedido: Integer);
begin
  try
    qryPedidos.Close;
    qryPedidos.SQL.Clear;
    qryPedidos.SQL.Add('SELECT p.numero_pedido, p.data_emissao, p.codigo_cliente, p.valor_total,');
    qryPedidos.SQL.Add('       c.nome as nome_cliente');
    qryPedidos.SQL.Add('FROM pedidos p');
    qryPedidos.SQL.Add('INNER JOIN clientes c ON c.codigo = p.codigo_cliente');
    qryPedidos.SQL.Add('WHERE p.numero_pedido = :numero_pedido');
    qryPedidos.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
    qryPedidos.Open;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar pedido: ' + E.Message);
  end;
end;

procedure TdmDados.CarregarItensPedido(ANumeroPedido: Integer);
begin
  try
    qryPedidosItens.Close;
    qryPedidosItens.SQL.Clear;
    qryPedidosItens.SQL.Add('SELECT pi.id, pi.numero_pedido, pi.codigo_produto, pi.quantidade,');
    qryPedidosItens.SQL.Add('       pi.valor_unitario, pi.valor_total, p.descricao as descricao_produto');
    qryPedidosItens.SQL.Add('FROM pedidos_produtos pi');
    qryPedidosItens.SQL.Add('INNER JOIN produtos p ON p.codigo = pi.codigo_produto');
    qryPedidosItens.SQL.Add('WHERE pi.numero_pedido = :numero_pedido');
    qryPedidosItens.SQL.Add('ORDER BY pi.id');
    qryPedidosItens.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
    qryPedidosItens.Open;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar itens do pedido: ' + E.Message);
  end;
end;

function TdmDados.ObterProximoNumeroPedido: Integer;
begin
  Result := 1;
  try
    qryAuxiliar.Close;
    qryAuxiliar.SQL.Clear;
    qryAuxiliar.SQL.Add('SELECT COALESCE(MAX(numero_pedido), 0) + 1 as proximo_numero FROM pedidos');
    qryAuxiliar.Open;
    
    if not qryAuxiliar.IsEmpty then
      Result := qryAuxiliar.Fields[0].AsInteger;
      
    qryAuxiliar.Close;
  except
    on E: Exception do
      raise Exception.Create('Erro ao obter próximo número do pedido: ' + E.Message);
  end;
end;

function TdmDados.PedidoExiste(ANumeroPedido: Integer): Boolean;
begin
  Result := False;
  try
    qryAuxiliar.Close;
    qryAuxiliar.SQL.Clear;
    qryAuxiliar.SQL.Add('SELECT COUNT(*) as total FROM pedidos WHERE numero_pedido = :numero_pedido');
    qryAuxiliar.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
    qryAuxiliar.Open;
    
    Result := qryAuxiliar.Fields[0].AsInteger > 0;
    qryAuxiliar.Close;
  except
    on E: Exception do
      raise Exception.Create('Erro ao verificar se pedido existe: ' + E.Message);
  end;
end;

end.