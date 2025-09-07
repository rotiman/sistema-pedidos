unit IPedidoServ;

interface

uses
  System.Generics.Collections, Pedido;

type
  IPedidoService = interface
    ['{C9F6E3B2-AD4E-5F7A-9B8C-2E3F4A5B6C7D}']
    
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

end.