unit PedidoController;

interface

uses
  System.SysUtils, System.Generics.Collections, Vcl.Dialogs, Vcl.Controls,
  IPedidoServ, Pedido, ExceptionHandler;

type
  TPedidoController = class
  private
    FPedidoService: IPedidoService;
    FExceptionHandler: TExceptionHandler;
    FPedidoAtual: TPedido;
    FItensAtual: TObjectList<TPedidoItem>;
    FModoEdicao: Boolean;
    FItemSelecionado: TPedidoItem;
    
    procedure LimparDados;
    procedure AtualizarTotalPedido;
    function ValidarDadosItem(ACodigoProduto: Integer; AQuantidade, AValorUnitario: Currency): Boolean;
    
  public
    constructor Create(APedidoService: IPedidoService);
    destructor Destroy; override;
    
    // Propriedades
    property PedidoAtual: TPedido read FPedidoAtual;
    property ItensAtual: TObjectList<TPedidoItem> read FItensAtual;
    property ModoEdicao: Boolean read FModoEdicao write FModoEdicao;
    property ItemSelecionado: TPedidoItem read FItemSelecionado write FItemSelecionado;
    
    // Operações de pedido
    function IniciarNovoPedido(ACodigoCliente: Integer): Boolean;
    function CarregarPedido(ANumeroPedido: Integer): Boolean;
    function GravarPedido: Boolean;
    function CancelarPedido(ANumeroPedido: Integer): Boolean;
    procedure LimparPedidoAtual;
    
    // Operações de itens
    function AdicionarItem(ACodigoProduto: Integer; AQuantidade, AValorUnitario: Currency): Boolean;
    function EditarItem(AItem: TPedidoItem; AQuantidade, AValorUnitario: Currency): Boolean;
    function RemoverItem(AItem: TPedidoItem): Boolean;
    function SelecionarItemParaEdicao(AItem: TPedidoItem): Boolean;
    procedure CancelarEdicaoItem;
    
    // Validações e consultas
    function ValidarCodigoCliente(ACodigoCliente: Integer): Boolean;
    function ValidarCodigoProduto(ACodigoProduto: Integer): Boolean;
    function ObterDescricaoProduto(ACodigoProduto: Integer): string;
    function ObterNomeCliente(ACodigoCliente: Integer): string;
    function PedidoExiste(ANumeroPedido: Integer): Boolean;
    
    // Utilitários
    function ObterTotalPedido: Currency;
    function ObterQuantidadeItens: Integer;
    function PedidoPossuiItens: Boolean;
    function PedidoFoiGravado: Boolean;
    
    // Eventos de notificação (para atualizar a view)
    type
      TNotificarAtualizacao = procedure of object;
      TNotificarErro = procedure(const AMensagem: string) of object;
      TNotificarSucesso = procedure(const AMensagem: string) of object;
      
    var
      OnAtualizarView: TNotificarAtualizacao;
      OnNotificarErro: TNotificarErro;
      OnNotificarSucesso: TNotificarSucesso;
  end;

implementation

{ TPedidoController }

constructor TPedidoController.Create(APedidoService: IPedidoService);
begin
  inherited Create;
  FPedidoService := APedidoService;
  FExceptionHandler := TExceptionHandler.Create;
  FItensAtual := TObjectList<TPedidoItem>.Create(True);
  FPedidoAtual := nil;
  FModoEdicao := False;
  FItemSelecionado := nil;
end;

destructor TPedidoController.Destroy;
begin
  LimparDados;
  FItensAtual.Free;
  FExceptionHandler.Free;
  inherited Destroy;
end;

procedure TPedidoController.LimparDados;
begin
  if Assigned(FPedidoAtual) then
  begin
    FPedidoAtual.Free;
    FPedidoAtual := nil;
  end;
  
  FItensAtual.Clear;
  FModoEdicao := False;
  FItemSelecionado := nil;
end;

procedure TPedidoController.AtualizarTotalPedido;
begin
  if Assigned(FPedidoAtual) then
  begin
    FPedidoAtual.ValorTotal := FPedidoService.CalcularTotalPedido(FItensAtual);
    if Assigned(OnAtualizarView) then
      OnAtualizarView;
  end;
end;

function TPedidoController.ValidarDadosItem(ACodigoProduto: Integer; AQuantidade, AValorUnitario: Currency): Boolean;
begin
  Result := False;
  
  try
    if ACodigoProduto <= 0 then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Código do produto deve ser informado');
      Exit;
    end;
    
    if not ValidarCodigoProduto(ACodigoProduto) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Produto não encontrado');
      Exit;
    end;
    
    if AQuantidade <= 0 then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Quantidade deve ser maior que zero');
      Exit;
    end;
    
    if AValorUnitario <= 0 then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Valor unitário deve ser maior que zero');
      Exit;
    end;
    
    Result := True;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao validar dados do item');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao validar dados: ' + E.Message);
    end;
  end;
end;

function TPedidoController.IniciarNovoPedido(ACodigoCliente: Integer): Boolean;
begin
  Result := False;
  
  try
    if not ValidarCodigoCliente(ACodigoCliente) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Cliente não encontrado');
      Exit;
    end;
    
    LimparDados;
    
    FPedidoAtual := FPedidoService.CriarNovoPedido(ACodigoCliente);
    if not Assigned(FPedidoAtual) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao criar novo pedido');
      Exit;
    end;
    
    Result := True;
    
    if Assigned(OnAtualizarView) then
      OnAtualizarView;
      
    if Assigned(OnNotificarSucesso) then
      OnNotificarSucesso('Novo pedido iniciado para o cliente: ' + FPedidoAtual.NomeCliente);
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao iniciar novo pedido');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao iniciar pedido: ' + E.Message);
    end;
  end;
end;

function TPedidoController.CarregarPedido(ANumeroPedido: Integer): Boolean;
var
  Pedido: TPedido;
  Itens: TObjectList<TPedidoItem>;
begin
  Result := False;
  
  try
    if ANumeroPedido <= 0 then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Número do pedido deve ser informado');
      Exit;
    end;
    
    if not PedidoExiste(ANumeroPedido) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Pedido não encontrado');
      Exit;
    end;
    
    if not FPedidoService.CarregarPedido(ANumeroPedido, Pedido, Itens) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao carregar pedido');
      Exit;
    end;
    
    LimparDados;
    
    FPedidoAtual := Pedido;
    
    // Copiar itens para a lista local
    if Assigned(Itens) then
    begin
      var I: Integer;
      for I := 0 to Itens.Count - 1 do
      begin
        var NovoItem := TPedidoItem.Create;
        NovoItem.Id := Itens[I].Id;
        NovoItem.NumeroPedido := Itens[I].NumeroPedido;
        NovoItem.CodigoProduto := Itens[I].CodigoProduto;
        NovoItem.Quantidade := Itens[I].Quantidade;
        NovoItem.ValorUnitario := Itens[I].ValorUnitario;
        NovoItem.ValorTotal := Itens[I].ValorTotal;
        NovoItem.DescricaoProduto := Itens[I].DescricaoProduto;
        FItensAtual.Add(NovoItem);
      end;
      Itens.Free;
    end;
    
    Result := True;
    
    if Assigned(OnAtualizarView) then
      OnAtualizarView;
      
    if Assigned(OnNotificarSucesso) then
      OnNotificarSucesso(Format('Pedido %d carregado com sucesso', [ANumeroPedido]));
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao carregar pedido');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao carregar pedido: ' + E.Message);
    end;
  end;
end;

function TPedidoController.GravarPedido: Boolean;
begin
  Result := False;
  
  try
    if not Assigned(FPedidoAtual) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Nenhum pedido em andamento');
      Exit;
    end;
    
    if FItensAtual.Count = 0 then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Pedido deve ter pelo menos um item');
      Exit;
    end;
    
    AtualizarTotalPedido;
    
    Result := FPedidoService.GravarPedido(FPedidoAtual, FItensAtual);
    
    if Result then
    begin
      if Assigned(OnNotificarSucesso) then
        OnNotificarSucesso(Format('Pedido %d gravado com sucesso!', [FPedidoAtual.NumeroPedido]));
    end
    else
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao gravar pedido');
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao gravar pedido');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao gravar pedido: ' + E.Message);
    end;
  end;
end;

function TPedidoController.CancelarPedido(ANumeroPedido: Integer): Boolean;
begin
  Result := False;
  
  try
    if ANumeroPedido <= 0 then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Número do pedido deve ser informado');
      Exit;
    end;
    
    if not PedidoExiste(ANumeroPedido) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Pedido não encontrado');
      Exit;
    end;
    
    if MessageDlg(Format('Deseja realmente cancelar o pedido %d?', [ANumeroPedido]), 
                  mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    
    Result := FPedidoService.CancelarPedido(ANumeroPedido);
    
    if Result then
    begin
      if Assigned(OnNotificarSucesso) then
        OnNotificarSucesso(Format('Pedido %d cancelado com sucesso!', [ANumeroPedido]));
    end
    else
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao cancelar pedido');
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao cancelar pedido');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao cancelar pedido: ' + E.Message);
    end;
  end;
end;

procedure TPedidoController.LimparPedidoAtual;
begin
  LimparDados;
  if Assigned(OnAtualizarView) then
    OnAtualizarView;
end;

function TPedidoController.AdicionarItem(ACodigoProduto: Integer; AQuantidade, AValorUnitario: Currency): Boolean;
var
  NovoItem: TPedidoItem;
begin
  Result := False;
  
  try
    if not Assigned(FPedidoAtual) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Nenhum pedido em andamento');
      Exit;
    end;
    
    if not ValidarDadosItem(ACodigoProduto, AQuantidade, AValorUnitario) then
      Exit;
    
    NovoItem := FPedidoService.AdicionarItemPedido(FPedidoAtual.NumeroPedido, 
                                                   ACodigoProduto, AQuantidade, AValorUnitario);
    
    if not Assigned(NovoItem) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao criar item do pedido');
      Exit;
    end;
    
    FItensAtual.Add(NovoItem);
    AtualizarTotalPedido;
    
    Result := True;
    
    if Assigned(OnNotificarSucesso) then
      OnNotificarSucesso('Item adicionado com sucesso');
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao adicionar item');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao adicionar item: ' + E.Message);
    end;
  end;
end;

function TPedidoController.EditarItem(AItem: TPedidoItem; AQuantidade, AValorUnitario: Currency): Boolean;
begin
  Result := False;
  
  try
    if not Assigned(AItem) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Item não selecionado');
      Exit;
    end;
    
    if not ValidarDadosItem(AItem.CodigoProduto, AQuantidade, AValorUnitario) then
      Exit;
    
    AItem.Quantidade := AQuantidade;
    AItem.ValorUnitario := AValorUnitario;
    AItem.CalcularValorTotal;
    
    AtualizarTotalPedido;
    FModoEdicao := False;
    FItemSelecionado := nil;
    
    Result := True;
    
    if Assigned(OnNotificarSucesso) then
      OnNotificarSucesso('Item editado com sucesso');
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao editar item');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao editar item: ' + E.Message);
    end;
  end;
end;

function TPedidoController.RemoverItem(AItem: TPedidoItem): Boolean;
begin
  Result := False;
  
  try
    if not Assigned(AItem) then
    begin
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Item não selecionado');
      Exit;
    end;
    
    if MessageDlg('Deseja realmente remover este item?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    
    FItensAtual.Remove(AItem);
    AtualizarTotalPedido;
    
    Result := True;
    
    if Assigned(OnNotificarSucesso) then
      OnNotificarSucesso('Item removido com sucesso');
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao remover item');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao remover item: ' + E.Message);
    end;
  end;
end;

function TPedidoController.SelecionarItemParaEdicao(AItem: TPedidoItem): Boolean;
begin
  Result := False;
  
  try
    if not Assigned(AItem) then
      Exit;
    
    FItemSelecionado := AItem;
    FModoEdicao := True;
    Result := True;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Erro ao selecionar item para edição');
      if Assigned(OnNotificarErro) then
        OnNotificarErro('Erro ao selecionar item: ' + E.Message);
    end;
  end;
end;

procedure TPedidoController.CancelarEdicaoItem;
begin
  FModoEdicao := False;
  FItemSelecionado := nil;
  if Assigned(OnAtualizarView) then
    OnAtualizarView;
end;

function TPedidoController.ValidarCodigoCliente(ACodigoCliente: Integer): Boolean;
begin
  Result := False;
  try
    Result := FPedidoService.ValidarClienteExiste(ACodigoCliente);
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao validar código do cliente');
  end;
end;

function TPedidoController.ValidarCodigoProduto(ACodigoProduto: Integer): Boolean;
begin
  Result := False;
  try
    Result := FPedidoService.ValidarProdutoExiste(ACodigoProduto);
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao validar código do produto');
  end;
end;

function TPedidoController.ObterDescricaoProduto(ACodigoProduto: Integer): string;
begin
  Result := '';
  try
    Result := FPedidoService.ObterDescricaoProduto(ACodigoProduto);
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao obter descrição do produto');
  end;
end;

function TPedidoController.ObterNomeCliente(ACodigoCliente: Integer): string;
begin
  Result := '';
  try
    Result := FPedidoService.ObterNomeCliente(ACodigoCliente);
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao obter nome do cliente');
  end;
end;

function TPedidoController.PedidoExiste(ANumeroPedido: Integer): Boolean;
begin
  Result := False;
  try
    Result := FPedidoService.PedidoExiste(ANumeroPedido);
  except
    on E: Exception do
      FExceptionHandler.HandleException(E, 'Erro ao verificar se pedido existe');
  end;
end;

function TPedidoController.ObterTotalPedido: Currency;
begin
  Result := 0;
  if Assigned(FPedidoAtual) then
    Result := FPedidoAtual.ValorTotal;
end;

function TPedidoController.ObterQuantidadeItens: Integer;
begin
  Result := FItensAtual.Count;
end;

function TPedidoController.PedidoPossuiItens: Boolean;
begin
  Result := FItensAtual.Count > 0;
end;

function TPedidoController.PedidoFoiGravado: Boolean;
begin
  Result := Assigned(FPedidoAtual) and (FPedidoAtual.NumeroPedido > 0);
end;

end.