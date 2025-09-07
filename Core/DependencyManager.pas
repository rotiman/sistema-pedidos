unit DependencyManager;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  IClienteRepo,
  IClienteServ,
  ClienteRepository,
  ClienteService,
  ClienteController,
  IProdutoRepo,
  IProdutoServ,
  ProdutoRepository,
  ProdutoService,
  ProdutoController,
  IPedidoRepo,
  IPedidoServ,
  PedidoRepository,
  PedidoService,
  PedidoController;

type
  // Singleton para gerenciar dependências
  TDependencyManager = class
  private
    class var FInstance: TDependencyManager;
    
    FConnection: TFDConnection;
    FClienteRepository: IClienteRepository;
    FClienteService: IClienteService;
    FClienteController: TClienteController;
    FProdutoRepository: IProdutoRepository;
    FProdutoService: IProdutoService;
    FProdutoController: TProdutoController;
    FPedidoRepository: IPedidoRepository;
    FPedidoService: IPedidoService;
    FPedidoController: TPedidoController;
    
    constructor CreatePrivate;
    procedure ConfigurarDependencias;
    procedure LiberarDependencias;
    
  public
    class function GetInstance: TDependencyManager;
    class procedure ReleaseInstance;
    
    destructor Destroy; override;
    
    // Métodos para obter instâncias
    function GetConnection: TFDConnection;
    function GetClienteRepository: IClienteRepository;
    function GetClienteService: IClienteService;
    function GetClienteController: TClienteController;
    function GetProdutoRepository: IProdutoRepository;
    function GetProdutoService: IProdutoService;
    function GetProdutoController: TProdutoController;
    function GetPedidoRepository: IPedidoRepository;
    function GetPedidoService: IPedidoService;
    function GetPedidoController: TPedidoController;
    
    // Métodos de configuração
    procedure InicializarDependencias(AConnection: TFDConnection);
    procedure FinalizarDependencias;
    
    // Propriedades somente leitura
    property Connection: TFDConnection read GetConnection;
    property ClienteRepository: IClienteRepository read GetClienteRepository;
    property ClienteService: IClienteService read GetClienteService;
    property ClienteController: TClienteController read GetClienteController;
    property ProdutoRepository: IProdutoRepository read GetProdutoRepository;
    property ProdutoService: IProdutoService read GetProdutoService;
    property ProdutoController: TProdutoController read GetProdutoController;
    property PedidoRepository: IPedidoRepository read GetPedidoRepository;
    property PedidoService: IPedidoService read GetPedidoService;
    property PedidoController: TPedidoController read GetPedidoController;
  end;

implementation

{ TDependencyManager }

class function TDependencyManager.GetInstance: TDependencyManager;
begin
  if not Assigned(FInstance) then
    FInstance := TDependencyManager.CreatePrivate;
  Result := FInstance;
end;

class procedure TDependencyManager.ReleaseInstance;
begin
  if Assigned(FInstance) then
  begin
    FInstance.Free;
    FInstance := nil;
  end;
end;

constructor TDependencyManager.CreatePrivate;
begin
  inherited Create;
  FConnection := nil;
  FClienteRepository := nil;
  FClienteService := nil;
  FClienteController := nil;
  FProdutoRepository := nil;
  FProdutoService := nil;
  FProdutoController := nil;
  FPedidoRepository := nil;
  FPedidoService := nil;
  FPedidoController := nil;
end;

destructor TDependencyManager.Destroy;
begin
  FinalizarDependencias;
  inherited Destroy;
end;

procedure TDependencyManager.InicializarDependencias(AConnection: TFDConnection);
begin
  if not Assigned(AConnection) then
    raise Exception.Create('Conexão não pode ser nula');
    
  FConnection := AConnection;
  ConfigurarDependencias;
end;

procedure TDependencyManager.ConfigurarDependencias;
begin
  try
    // Verificar se a conexão está ativa
    if not FConnection.Connected then
      raise Exception.Create('Conexão com o banco de dados não está ativa');
    
    // Criar Repositories
    FClienteRepository := TClienteRepository.Create(FConnection);
    FProdutoRepository := TProdutoRepository.Create(FConnection);
    FPedidoRepository := TPedidoRepository.Create(FConnection);
    
    // Criar Services injetando Repositories
    FClienteService := TClienteService.Create(FClienteRepository);
    FProdutoService := TProdutoService.Create(FProdutoRepository);
    FPedidoService := TPedidoService.Create(FPedidoRepository, FClienteRepository, FProdutoRepository);
    
    // Criar Controllers injetando Services
    FClienteController := TClienteController.Create(FClienteService);
    FProdutoController := TProdutoController.Create(FProdutoService);
    FPedidoController := TPedidoController.Create(FPedidoService);
    
  except
    on E: Exception do
    begin
      LiberarDependencias;
      raise Exception.Create('Erro ao configurar dependências: ' + E.Message);
    end;
  end;
end;

procedure TDependencyManager.LiberarDependencias;
begin
  // Liberar na ordem inversa da criação
  if Assigned(FPedidoController) then
  begin
    FPedidoController.Free;
    FPedidoController := nil;
  end;
  
  if Assigned(FProdutoController) then
  begin
    FProdutoController.Free;
    FProdutoController := nil;
  end;
  
  if Assigned(FClienteController) then
  begin
    FClienteController.Free;
    FClienteController := nil;
  end;
  
  // Interfaces são liberadas automaticamente pelo reference counting
  FPedidoService := nil;
  FProdutoService := nil;
  FClienteService := nil;
  FPedidoRepository := nil;
  FProdutoRepository := nil;
  FClienteRepository := nil;
  
  // Conexão é gerenciada externamente, apenas removemos a referência
  FConnection := nil;
end;

procedure TDependencyManager.FinalizarDependencias;
begin
  LiberarDependencias;
end;

function TDependencyManager.GetConnection: TFDConnection;
begin
  if not Assigned(FConnection) then
    raise Exception.Create('Dependências não foram inicializadas. Chame InicializarDependencias primeiro.');
  Result := FConnection;
end;

function TDependencyManager.GetClienteRepository: IClienteRepository;
begin
  if not Assigned(FClienteRepository) then
    raise Exception.Create('Repository não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FClienteRepository;
end;

function TDependencyManager.GetClienteService: IClienteService;
begin
  if not Assigned(FClienteService) then
    raise Exception.Create('Service não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FClienteService;
end;

function TDependencyManager.GetClienteController: TClienteController;
begin
  if not Assigned(FClienteController) then
    raise Exception.Create('Controller não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FClienteController;
end;

function TDependencyManager.GetProdutoRepository: IProdutoRepository;
begin
  if not Assigned(FProdutoRepository) then
    raise Exception.Create('ProdutoRepository não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FProdutoRepository;
end;

function TDependencyManager.GetProdutoService: IProdutoService;
begin
  if not Assigned(FProdutoService) then
    raise Exception.Create('ProdutoService não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FProdutoService;
end;

function TDependencyManager.GetProdutoController: TProdutoController;
begin
  if not Assigned(FProdutoController) then
    raise Exception.Create('ProdutoController não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FProdutoController;
end;

function TDependencyManager.GetPedidoRepository: IPedidoRepository;
begin
  if not Assigned(FPedidoRepository) then
    raise Exception.Create('PedidoRepository não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FPedidoRepository;
end;

function TDependencyManager.GetPedidoService: IPedidoService;
begin
  if not Assigned(FPedidoService) then
    raise Exception.Create('PedidoService não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FPedidoService;
end;

function TDependencyManager.GetPedidoController: TPedidoController;
begin
  if not Assigned(FPedidoController) then
    raise Exception.Create('PedidoController não foi inicializado. Chame InicializarDependencias primeiro.');
  Result := FPedidoController;
end;

end.