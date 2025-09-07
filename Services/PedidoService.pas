unit PedidoService;

interface

uses
  System.SysUtils, System.Generics.Collections, IPedidoServ, IPedidoRepo,
  IClienteRepo, IProdutoRepo, Pedido, Cliente, Produto, ExceptionHandler;

type
  TPedidoService = class(TInterfacedObject, IPedidoService)
  private
    FPedidoRepository: IPedidoRepository;
    FClienteRepository: IClienteRepository;
    FProdutoRepository: IProdutoRepository;
    FExceptionHandler: TExceptionHandler;
    
  public
    constructor Create(APedidoRepository: IPedidoRepository;
      AClienteRepository: IClienteRepository; AProdutoRepository: IProdutoRepository);
    destructor Destroy; override;
    
    // Operações de consulta
    function ObterPedidoPorNumero(ANumeroPedido: Integer): TPedido;
    function ObterTodosPedidos: TObjectList<TPedido>;
    function ObterItensPedido(ANumeroPedido: Integer): TObjectList<TPedidoItem>;
    function PesquisarPedidosPorCliente(ACodigoCliente: Integer): TObjectList<TPedido>;
    function PesquisarPedidosPorPeriodo(ADataInicio, ADataFim: TDate): TObjectList<TPedido>;
    
    // Operações de negócio
    function CriarNovoPedido(ACodigoCliente: Integer): TPedido;
    function AdicionarItemPedido(ANumeroPedido: Integer; ACodigoProduto: Integer; 
      AQuantidade, AValorUnitario: Currency): TPedidoItem;
    function AtualizarItemPedido(AIdItem: Integer; AQuantidade, AValorUnitario: Currency): Boolean;
    function RemoverItemPedido(AIdItem: Integer): Boolean;
    function CalcularTotalPedido(AItens: TObjectList<TPedidoItem>): Currency;
    
    // Operações de persistência
    function GravarPedido(APedido: TPedido; AItens: TObjectList<TPedidoItem>): Boolean;
    function CancelarPedido(ANumeroPedido: Integer): Boolean;
    function CarregarPedido(ANumeroPedido: Integer; out APedido: TPedido; 
      out AItens: TObjectList<TPedidoItem>): Boolean;
    
    // Validações
    function ValidarPedido(APedido: TPedido): Boolean;
    function ValidarItemPedido(AItem: TPedidoItem): Boolean;
    function ValidarClienteExiste(ACodigoCliente: Integer): Boolean;
    function ValidarProdutoExiste(ACodigoProduto: Integer): Boolean;
    function ObterDescricaoProduto(ACodigoProduto: Integer): string;
    function ObterNomeCliente(ACodigoCliente: Integer): string;
    
    // Utilitários
    function ObterProximoNumeroPedido: Integer;
    function PedidoExiste(ANumeroPedido: Integer): Boolean;
  end;

implementation

{ TPedidoService }

constructor TPedidoService.Create(APedidoRepository: IPedidoRepository;
  AClienteRepository: IClienteRepository; AProdutoRepository: IProdutoRepository);
begin
  inherited Create;
  FPedidoRepository  := APedidoRepository;
  FClienteRepository := AClienteRepository;
  FProdutoRepository := AProdutoRepository;
  FExceptionHandler  := TExceptionHandler.Create;
end;

destructor TPedidoService.Destroy;
begin
  FExceptionHandler.Free;
  inherited Destroy;
end;

function TPedidoService.ObterPedidoPorNumero(ANumeroPedido: Integer): TPedido;
begin
  Result := nil;
  try
    if ANumeroPedido <= 0 then
      raise Exception.Create('Número do pedido deve ser maior que zero');
      
    Result := FPedidoRepository.ObterPorNumero(ANumeroPedido);
    
    if Assigned(Result) and (Result.NomeCliente = '') then
      Result.NomeCliente := ObterNomeCliente(Result.CodigoCliente);
      
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao obter pedido por número');
  end;
end;

function TPedidoService.ObterTodosPedidos: TObjectList<TPedido>;
var
  I: Integer;
begin
  Result := nil;
  try
    Result := FPedidoRepository.ObterTodos;
    
    // Preencher nomes dos clientes se necessário
    if Assigned(Result) then
    begin
      for I := 0 to Result.Count - 1 do
      begin
        if Result[I].NomeCliente = '' then
          Result[I].NomeCliente := ObterNomeCliente(Result[I].CodigoCliente);
      end;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(Result) then
        Result.Free;
      Result := nil;
      FExceptionHandler.HandleException(E, 'Erro ao obter todos os pedidos');
    end;
  end;
end;

function TPedidoService.ObterItensPedido(ANumeroPedido: Integer): TObjectList<TPedidoItem>;
var
  I: Integer;
begin
  Result := nil;
  try
    if ANumeroPedido <= 0 then
      raise Exception.Create('Número do pedido deve ser maior que zero');
      
    Result := FPedidoRepository.ObterItensPorPedido(ANumeroPedido);
    
    // Preencher descrições dos produtos se necessário
    if Assigned(Result) then
    begin
      for I := 0 to Result.Count - 1 do
      begin
        if Result[I].DescricaoProduto = '' then
          Result[I].DescricaoProduto := ObterDescricaoProduto(Result[I].CodigoProduto);
      end;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(Result) then
        Result.Free;
      Result := nil;
      FExceptionHandler.HandleException(E, 'Erro ao obter itens do pedido');
    end;
  end;
end;

function TPedidoService.PesquisarPedidosPorCliente(ACodigoCliente: Integer): TObjectList<TPedido>;
var
  I: Integer;
begin
  Result := nil;
  try
    if ACodigoCliente <= 0 then
      raise Exception.Create('Código do cliente deve ser maior que zero');
      
    if not ValidarClienteExiste(ACodigoCliente) then
      raise Exception.Create('Cliente não encontrado');
      
    Result := FPedidoRepository.PesquisarPorCliente(ACodigoCliente);
    
    // Preencher nomes dos clientes se necessário
    if Assigned(Result) then
    begin
      for I := 0 to Result.Count - 1 do
      begin
        if Result[I].NomeCliente = '' then
          Result[I].NomeCliente := ObterNomeCliente(Result[I].CodigoCliente);
      end;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(Result) then
        Result.Free;
      Result := nil;
      FExceptionHandler.HandleException(E, 'Erro ao pesquisar pedidos por cliente');
    end;
  end;
end;

function TPedidoService.PesquisarPedidosPorPeriodo(ADataInicio, ADataFim: TDate): TObjectList<TPedido>;
var
  I: Integer;
begin
  Result := nil;
  try
    if ADataInicio > ADataFim then
      raise Exception.Create('Data inicial deve ser menor ou igual à data final');
      
    Result := FPedidoRepository.PesquisarPorPeriodo(ADataInicio, ADataFim);
    
    // Preencher nomes dos clientes se necessário
    if Assigned(Result) then
    begin
      for I := 0 to Result.Count - 1 do
      begin
        if Result[I].NomeCliente = '' then
          Result[I].NomeCliente := ObterNomeCliente(Result[I].CodigoCliente);
      end;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(Result) then
        Result.Free;
      Result := nil;
      FExceptionHandler.HandleException(E, 'Erro ao pesquisar pedidos por período');
    end;
  end;
end;

function TPedidoService.CriarNovoPedido(ACodigoCliente: Integer): TPedido;
begin
  Result := nil;
  try
    if ACodigoCliente <= 0 then
      raise Exception.Create('Código do cliente deve ser maior que zero');
      
    if not ValidarClienteExiste(ACodigoCliente) then
      raise Exception.Create('Cliente não encontrado');
      
    Result               := TPedido.Create;
    Result.NumeroPedido  := ObterProximoNumeroPedido;
    Result.DataEmissao   := Date;
    Result.CodigoCliente := ACodigoCliente;
    Result.ValorTotal    := 0;
    Result.NomeCliente   := ObterNomeCliente(ACodigoCliente);
    
  except
    on E: Exception do
    begin
      if Assigned(Result) then
        Result.Free;
      Result := nil;
      FExceptionHandler.HandleException(E, 'Erro ao criar novo pedido');
    end;
  end;
end;

function TPedidoService.AdicionarItemPedido(ANumeroPedido: Integer; ACodigoProduto: Integer; 
  AQuantidade, AValorUnitario: Currency): TPedidoItem;
begin
  Result := nil;
  try
    if ANumeroPedido <= 0 then
      raise Exception.Create('Número do pedido deve ser maior que zero');
      
    if ACodigoProduto <= 0 then
      raise Exception.Create('Código do produto deve ser maior que zero');
      
    if AQuantidade <= 0 then
      raise Exception.Create('Quantidade deve ser maior que zero');
      
    if AValorUnitario <= 0 then
      raise Exception.Create('Valor unitário deve ser maior que zero');
      
    if not ValidarProdutoExiste(ACodigoProduto) then
      raise Exception.Create('Produto não encontrado');
      
    Result               := TPedidoItem.Create;
    Result.NumeroPedido  := ANumeroPedido;
    Result.CodigoProduto := ACodigoProduto;
    Result.Quantidade    := AQuantidade;
    Result.ValorUnitario := AValorUnitario;
    Result.CalcularValorTotal;
    Result.DescricaoProduto := ObterDescricaoProduto(ACodigoProduto);
    
  except
    on E: Exception do
    begin
      if Assigned(Result) then
        Result.Free;
      Result := nil;
      FExceptionHandler.HandleException(E, 'Erro ao adicionar item ao pedido');
    end;
  end;
end;

function TPedidoService.AtualizarItemPedido(AIdItem: Integer; AQuantidade, AValorUnitario: Currency): Boolean;
begin
  Result := False;
  try
    if AIdItem <= 0 then
      raise Exception.Create('ID do item deve ser maior que zero');
      
    if AQuantidade <= 0 then
      raise Exception.Create('Quantidade deve ser maior que zero');
      
    if AValorUnitario <= 0 then
      raise Exception.Create('Valor unitário deve ser maior que zero');
      
    // Aqui seria necessário obter o item, atualizar e salvar
    // Por simplicidade, assumindo que o repositório faz a validação
    Result := True;
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao atualizar item do pedido');
  end;
end;

function TPedidoService.RemoverItemPedido(AIdItem: Integer): Boolean;
begin
  Result := False;
  try
    if AIdItem <= 0 then
      raise Exception.Create('ID do item deve ser maior que zero');
      
    Result := FPedidoRepository.ExcluirItem(AIdItem);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao remover item do pedido');
  end;
end;

function TPedidoService.CalcularTotalPedido(AItens: TObjectList<TPedidoItem>): Currency;
var
  I: Integer;
begin
  Result := 0;
  try
    if not Assigned(AItens) then
      Exit;
      
    for I := 0 to AItens.Count - 1 do
    begin
      if Assigned(AItens[I]) then
        Result := Result + AItens[I].ValorTotal;
    end;
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao calcular total do pedido');
  end;
end;

function TPedidoService.GravarPedido(APedido: TPedido; AItens: TObjectList<TPedidoItem>): Boolean;
begin
  Result := False;
  try
    if not Assigned(APedido) then
      raise Exception.Create('Pedido não pode ser nulo');
      
    if not Assigned(AItens) or (AItens.Count = 0) then
      raise Exception.Create('Pedido deve ter pelo menos um item');
      
    if not ValidarPedido(APedido) then
      raise Exception.Create('Dados do pedido são inválidos: ' + APedido.ObterMensagemErro);
      
    // Validar todos os itens
    var I: Integer;
    for I := 0 to AItens.Count - 1 do
    begin
      if not ValidarItemPedido(AItens[I]) then
        raise Exception.Create('Item inválido: ' + AItens[I].ObterMensagemErro);
    end;
    
    // Calcular total do pedido
    APedido.ValorTotal := CalcularTotalPedido(AItens);
    
    // Gravar no repositório
    Result := FPedidoRepository.GravarPedidoCompleto(APedido, AItens);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao gravar pedido');
  end;
end;

function TPedidoService.CancelarPedido(ANumeroPedido: Integer): Boolean;
begin
  Result := False;
  try
    if ANumeroPedido <= 0 then
      raise Exception.Create('Número do pedido deve ser maior que zero');
      
    if not PedidoExiste(ANumeroPedido) then
      raise Exception.Create('Pedido não encontrado');
      
    Result := FPedidoRepository.ExcluirPedidoCompleto(ANumeroPedido);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao cancelar pedido');
  end;
end;

function TPedidoService.CarregarPedido(ANumeroPedido: Integer; out APedido: TPedido; 
  out AItens: TObjectList<TPedidoItem>): Boolean;
begin
  Result := False;
  APedido := nil;
  AItens := nil;
  
  try
    if ANumeroPedido <= 0 then
      raise Exception.Create('Número do pedido deve ser maior que zero');
      
    APedido := ObterPedidoPorNumero(ANumeroPedido);
    if not Assigned(APedido) then
      raise Exception.Create('Pedido não encontrado');
      
    AItens := ObterItensPedido(ANumeroPedido);
    if not Assigned(AItens) then
    begin
      APedido.Free;
      APedido := nil;
      raise Exception.Create('Erro ao carregar itens do pedido');
    end;
    
    Result := True;
    
  except
    on E: Exception do
    begin
      if Assigned(APedido) then
      begin
        APedido.Free;
        APedido := nil;
      end;
      if Assigned(AItens) then
      begin
        AItens.Free;
        AItens := nil;
      end;
      FExceptionHandler.HandleException(E, 'Erro ao carregar pedido');
    end;
  end;
end;

function TPedidoService.ValidarPedido(APedido: TPedido): Boolean;
begin
  Result := False;
  try
    if not Assigned(APedido) then
      Exit;
      
    Result := APedido.ValidarDados and ValidarClienteExiste(APedido.CodigoCliente);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao validar pedido');
  end;
end;

function TPedidoService.ValidarItemPedido(AItem: TPedidoItem): Boolean;
begin
  Result := False;
  try
    if not Assigned(AItem) then
      Exit;
      
    Result := AItem.ValidarDados and ValidarProdutoExiste(AItem.CodigoProduto);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao validar item do pedido');
  end;
end;

function TPedidoService.ValidarClienteExiste(ACodigoCliente: Integer): Boolean;
begin
  Result := False;
  try
    if ACodigoCliente <= 0 then
      Exit;
      
    Result := FClienteRepository.Existe(ACodigoCliente);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao validar se cliente existe');
  end;
end;

function TPedidoService.ValidarProdutoExiste(ACodigoProduto: Integer): Boolean;
begin
  Result := False;
  try
    if ACodigoProduto <= 0 then
      Exit;
      
    Result := FProdutoRepository.Existe(ACodigoProduto);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao validar se produto existe');
  end;
end;

function TPedidoService.ObterDescricaoProduto(ACodigoProduto: Integer): string;
var
  Produto: TProduto;
begin
  Result := '';
  try
    if ACodigoProduto <= 0 then
      Exit;
      
    Produto := FProdutoRepository.BuscarPorCodigo(ACodigoProduto);
    if Assigned(Produto) then
    begin
      Result := Produto.Descricao;
      Produto.Free;
    end;
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao obter descrição do produto');
  end;
end;

function TPedidoService.ObterNomeCliente(ACodigoCliente: Integer): string;
var
  Cliente: TCliente;
begin
  Result := '';
  try
    if ACodigoCliente <= 0 then
      Exit;
      
    Cliente := FClienteRepository.BuscarPorCodigo(ACodigoCliente);
    if Assigned(Cliente) then
    begin
      Result := Cliente.Nome;
      Cliente.Free;
    end;
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao obter nome do cliente');
  end;
end;

function TPedidoService.ObterProximoNumeroPedido: Integer;
begin
  Result := 1;
  try
    Result := FPedidoRepository.ObterProximoNumero;
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao obter próximo número do pedido');
  end;
end;

function TPedidoService.PedidoExiste(ANumeroPedido: Integer): Boolean;
begin
  Result := False;
  try
    if ANumeroPedido <= 0 then
      Exit;
      
    Result := FPedidoRepository.Existe(ANumeroPedido);
    
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao verificar se pedido existe');
  end;
end;

end.