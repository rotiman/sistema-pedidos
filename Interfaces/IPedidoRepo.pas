unit IPedidoRepo;

interface

uses
  System.Generics.Collections, Pedido;

type
  IPedidoRepository = interface
    ['{B8E5F2A1-9C3D-4E6F-8A7B-1D2E3F4A5B6C}']
    
    // Operações básicas de pedidos
    function ObterPorNumero(ANumeroPedido: Integer): TPedido;
    function ObterTodos: TObjectList<TPedido>;
    function ObterProximoNumero: Integer;
    function Existe(ANumeroPedido: Integer): Boolean;
    
    // Operações de persistência de pedidos
    function Inserir(APedido: TPedido): Boolean;
    function Atualizar(APedido: TPedido): Boolean;
    function Excluir(ANumeroPedido: Integer): Boolean;
    
    // Operações de itens do pedido
    function ObterItensPorPedido(ANumeroPedido: Integer): TObjectList<TPedidoItem>;
    function InserirItem(AItem: TPedidoItem): Boolean;
    function AtualizarItem(AItem: TPedidoItem): Boolean;
    function ExcluirItem(AIdItem: Integer): Boolean;
    function ExcluirTodosItens(ANumeroPedido: Integer): Boolean;
    
    // Operações com transação
    function GravarPedidoCompleto(APedido: TPedido; AItens: TObjectList<TPedidoItem>): Boolean;
    function ExcluirPedidoCompleto(ANumeroPedido: Integer): Boolean;
    
    // Operações de consulta
    function PesquisarPorCliente(ACodigoCliente: Integer): TObjectList<TPedido>;
    function PesquisarPorPeriodo(ADataInicio, ADataFim: TDate): TObjectList<TPedido>;
  end;

implementation

end.