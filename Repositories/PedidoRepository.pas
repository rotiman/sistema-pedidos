unit PedidoRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, Data.DB, FireDAC.Comp.Client,
  FireDAC.Stan.Param, IPedidoRepo, Pedido, ExceptionHandler;

type
  TPedidoRepository = class(TInterfacedObject, IPedidoRepository)
  private
    FConnection: TFDConnection;
    FExceptionHandler: TExceptionHandler;
    
  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;
    
    function ObterPorNumero(ANumeroPedido: Integer): TPedido;
    function ObterTodos: TObjectList<TPedido>;
    function ObterProximoNumero: Integer;
    function Existe(ANumeroPedido: Integer): Boolean;
    function Inserir(APedido: TPedido): Boolean;
    function Atualizar(APedido: TPedido): Boolean;
    function Excluir(ANumeroPedido: Integer): Boolean;
    function ObterItensPorPedido(ANumeroPedido: Integer): TObjectList<TPedidoItem>;
    function InserirItem(AItem: TPedidoItem): Boolean;
    function AtualizarItem(AItem: TPedidoItem): Boolean;
    function ExcluirItem(AIdItem: Integer): Boolean;
    function ExcluirTodosItens(ANumeroPedido: Integer): Boolean;
    function GravarPedidoCompleto(APedido: TPedido; AItens: TObjectList<TPedidoItem>): Boolean;
    function ExcluirPedidoCompleto(ANumeroPedido: Integer): Boolean;
    function PesquisarPorCliente(ACodigoCliente: Integer): TObjectList<TPedido>;
    function PesquisarPorPeriodo(ADataInicio, ADataFim: TDate): TObjectList<TPedido>;
  end;

implementation

constructor TPedidoRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
  FExceptionHandler := TExceptionHandler.Create;
end;

destructor TPedidoRepository.Destroy;
begin
  FExceptionHandler.Free;
  inherited Destroy;
end;

function TPedidoRepository.ObterPorNumero(ANumeroPedido: Integer): TPedido;
var
  Query: TFDQuery;
begin
  Result := nil;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'SELECT numero_pedido, data_emissao, codigo_cliente, valor_total ' +
                        'FROM pedidos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.Open;
      
      if not Query.Eof then
      begin
        Result := TPedido.Create;
        Result.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Result.DataEmissao := Query.FieldByName('data_emissao').AsDateTime;
        Result.CodigoCliente := Query.FieldByName('codigo_cliente').AsInteger;
        Result.ValorTotal := Query.FieldByName('valor_total').AsCurrency;
      end;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'ObterPorNumero');
      Result := nil;
    end;
  end;
end;

function TPedidoRepository.ObterTodos: TObjectList<TPedido>;
begin
  Result := TObjectList<TPedido>.Create(True);
end;

function TPedidoRepository.ObterProximoNumero: Integer;
var
  Query: TFDQuery;
begin
  Result := 1;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'SELECT COALESCE(MAX(numero_pedido), 0) + 1 as proximo_numero FROM pedidos';
      Query.Open;
      
      if not Query.Eof then
        Result := Query.FieldByName('proximo_numero').AsInteger;
        
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'ObterProximoNumero');
      Result := 1;
    end;
  end;
end;

function TPedidoRepository.Existe(ANumeroPedido: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'SELECT COUNT(*) as total FROM pedidos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.Open;
      
      Result := Query.FieldByName('total').AsInteger > 0;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Existe');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.Inserir(APedido: TPedido): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'INSERT INTO pedidos (numero_pedido, data_emissao, codigo_cliente, valor_total) ' +
                        'VALUES (:numero_pedido, :data_emissao, :codigo_cliente, :valor_total)';
      
      Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
      Query.ParamByName('data_emissao').AsDate := APedido.DataEmissao;
      Query.ParamByName('codigo_cliente').AsInteger := APedido.CodigoCliente;
      Query.ParamByName('valor_total').AsCurrency := APedido.ValorTotal;
      
      Query.ExecSQL;
      Result := True;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Inserir');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.Atualizar(APedido: TPedido): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'UPDATE pedidos SET ' +
                        'data_emissao = :data_emissao, ' +
                        'codigo_cliente = :codigo_cliente, ' +
                        'valor_total = :valor_total ' +
                        'WHERE numero_pedido = :numero_pedido';
      
      Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
      Query.ParamByName('data_emissao').AsDate := APedido.DataEmissao;
      Query.ParamByName('codigo_cliente').AsInteger := APedido.CodigoCliente;
      Query.ParamByName('valor_total').AsCurrency := APedido.ValorTotal;
      
      Query.ExecSQL;
      Result := Query.RowsAffected > 0;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Atualizar');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.Excluir(ANumeroPedido: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'DELETE FROM pedidos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      
      Query.ExecSQL;
      Result := Query.RowsAffected > 0;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'Excluir');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.ObterItensPorPedido(ANumeroPedido: Integer): TObjectList<TPedidoItem>;
var
  Query: TFDQuery;
  Item: TPedidoItem;
begin
  Result := TObjectList<TPedidoItem>.Create(True);
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'SELECT pp.id, pp.numero_pedido, pp.codigo_produto, pp.quantidade, ' +
                        'pp.valor_unitario, pp.valor_total, p.descricao as descricao_produto ' +
                        'FROM pedidos_produtos pp ' +
                        'LEFT JOIN produtos p ON p.codigo = pp.codigo_produto ' +
                        'WHERE pp.numero_pedido = :numero_pedido ' +
                        'ORDER BY pp.id';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.Open;
      
      while not Query.Eof do
      begin
        Item := TPedidoItem.Create;
        Item.Id := Query.FieldByName('id').AsInteger;
        Item.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Item.CodigoProduto := Query.FieldByName('codigo_produto').AsInteger;
        Item.Quantidade := Query.FieldByName('quantidade').AsCurrency;
        Item.ValorUnitario := Query.FieldByName('valor_unitario').AsCurrency;
        Item.ValorTotal := Query.FieldByName('valor_total').AsCurrency;
        Item.DescricaoProduto := Query.FieldByName('descricao_produto').AsString;
        
        Result.Add(Item);
        Query.Next;
      end;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'ObterItensPorPedido');
      Result.Clear;
    end;
  end;
end;

function TPedidoRepository.InserirItem(AItem: TPedidoItem): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'INSERT INTO pedidos_produtos (numero_pedido, codigo_produto, quantidade, valor_unitario, valor_total) ' +
                        'VALUES (:numero_pedido, :codigo_produto, :quantidade, :valor_unitario, :valor_total)';
      
      Query.ParamByName('numero_pedido').AsInteger := AItem.NumeroPedido;
      Query.ParamByName('codigo_produto').AsInteger := AItem.CodigoProduto;
      Query.ParamByName('quantidade').AsCurrency := AItem.Quantidade;
      Query.ParamByName('valor_unitario').AsCurrency := AItem.ValorUnitario;
      Query.ParamByName('valor_total').AsCurrency := AItem.ValorTotal;
      
      Query.ExecSQL;
      Result := True;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'InserirItem');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.AtualizarItem(AItem: TPedidoItem): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'UPDATE pedidos_produtos SET ' +
                        'codigo_produto = :codigo_produto, ' +
                        'quantidade = :quantidade, ' +
                        'valor_unitario = :valor_unitario, ' +
                        'valor_total = :valor_total ' +
                        'WHERE id = :id';
      
      Query.ParamByName('id').AsInteger := AItem.Id;
      Query.ParamByName('codigo_produto').AsInteger := AItem.CodigoProduto;
      Query.ParamByName('quantidade').AsCurrency := AItem.Quantidade;
      Query.ParamByName('valor_unitario').AsCurrency := AItem.ValorUnitario;
      Query.ParamByName('valor_total').AsCurrency := AItem.ValorTotal;
      
      Query.ExecSQL;
      Result := Query.RowsAffected > 0;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'AtualizarItem');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.ExcluirItem(AIdItem: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'DELETE FROM pedidos_produtos WHERE id = :id';
      Query.ParamByName('id').AsInteger := AIdItem;
      
      Query.ExecSQL;
      Result := Query.RowsAffected > 0;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'ExcluirItem');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.ExcluirTodosItens(ANumeroPedido: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      Query.SQL.Text := 'DELETE FROM pedidos_produtos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      
      Query.ExecSQL;
      Result := True; // Sempre retorna True, mesmo se não houver itens para excluir
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FExceptionHandler.HandleException(E, 'ExcluirTodosItens');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.GravarPedidoCompleto(APedido: TPedido; AItens: TObjectList<TPedidoItem>): Boolean;
var
  Query: TFDQuery;
  I: Integer;
  Item: TPedidoItem;
begin
  Result := False;
  
  try
    FConnection.StartTransaction;
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      
      // Inserir ou atualizar o pedido
      Query.SQL.Text := 'INSERT INTO pedidos (numero_pedido, data_emissao, codigo_cliente, valor_total) ' +
                        'VALUES (:numero_pedido, :data_emissao, :codigo_cliente, :valor_total) ' +
                        'ON DUPLICATE KEY UPDATE ' +
                        'data_emissao = VALUES(data_emissao), ' +
                        'codigo_cliente = VALUES(codigo_cliente), ' +
                        'valor_total = VALUES(valor_total)';
      
      Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
      Query.ParamByName('data_emissao').AsDate := APedido.DataEmissao;
      Query.ParamByName('codigo_cliente').AsInteger := APedido.CodigoCliente;
      Query.ParamByName('valor_total').AsCurrency := APedido.ValorTotal;
      Query.ExecSQL;
      
      // Excluir itens existentes do pedido
      Query.SQL.Text := 'DELETE FROM pedidos_produtos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
      Query.ExecSQL;
      
      // Inserir novos itens
      if Assigned(AItens) then
      begin
        for I := 0 to AItens.Count - 1 do
        begin
          Item := AItens[I];
          Query.SQL.Text := 'INSERT INTO pedidos_produtos (numero_pedido, codigo_produto, quantidade, valor_unitario, valor_total) ' +
                            'VALUES (:numero_pedido, :codigo_produto, :quantidade, :valor_unitario, :valor_total)';
          
          Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
          Query.ParamByName('codigo_produto').AsInteger := Item.CodigoProduto;
          Query.ParamByName('quantidade').AsCurrency := Item.Quantidade;
          Query.ParamByName('valor_unitario').AsCurrency := Item.ValorUnitario;
          Query.ParamByName('valor_total').AsCurrency := Item.ValorTotal;
          Query.ExecSQL;
        end;
      end;
      
      FConnection.Commit;
      Result := True;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FConnection.Rollback;
      FExceptionHandler.HandleException(E, 'GravarPedidoCompleto');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.ExcluirPedidoCompleto(ANumeroPedido: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  try
    FConnection.StartTransaction;
    Query := TFDQuery.Create(nil);
    try
      Query.Connection := FConnection;
      
      // Excluir itens do pedido
      Query.SQL.Text := 'DELETE FROM pedidos_produtos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.ExecSQL;
      
      // Excluir o pedido
      Query.SQL.Text := 'DELETE FROM pedidos WHERE numero_pedido = :numero_pedido';
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.ExecSQL;
      
      FConnection.Commit;
      Result := True;
      
    finally
      Query.Free;
    end;
    
  except
    on E: Exception do
    begin
      FConnection.Rollback;
      FExceptionHandler.HandleException(E, 'ExcluirPedidoCompleto');
      Result := False;
    end;
  end;
end;

function TPedidoRepository.PesquisarPorCliente(ACodigoCliente: Integer): TObjectList<TPedido>;
begin
  Result := TObjectList<TPedido>.Create(True);
end;

function TPedidoRepository.PesquisarPorPeriodo(ADataInicio, ADataFim: TDate): TObjectList<TPedido>;
begin
  Result := TObjectList<TPedido>.Create(True);
end;

end.
