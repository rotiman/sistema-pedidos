unit Pedido;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  TPedido = class
  private
    FNumeroPedido: Integer;
    FDataEmissao: TDate;
    FCodigoCliente: Integer;
    FValorTotal: Currency;
    FNomeCliente: string; // Para exibição
    
  public
    constructor Create;
    destructor Destroy; override;
    
    // Métodos de validação
    function ValidarDados: Boolean;
    function ObterMensagemErro: string;
    
    // Métodos utilitários
    function ToString: string; override;
    function Clone: TPedido;
    
    // Propriedades
    property NumeroPedido: Integer read FNumeroPedido write FNumeroPedido;
    property DataEmissao: TDate read FDataEmissao write FDataEmissao;
    property CodigoCliente: Integer read FCodigoCliente write FCodigoCliente;
    property ValorTotal: Currency read FValorTotal write FValorTotal;
    property NomeCliente: string read FNomeCliente write FNomeCliente;
  end;

  TPedidoItem = class
  private
    FId: Integer;
    FNumeroPedido: Integer;
    FCodigoProduto: Integer;
    FQuantidade: Currency;
    FValorUnitario: Currency;
    FValorTotal: Currency;
    FDescricaoProduto: string; // Para exibição
    
  public
    constructor Create;
    destructor Destroy; override;
    
    // Métodos de validação
    function ValidarDados: Boolean;
    function ObterMensagemErro: string;
    
    // Métodos utilitários
    procedure CalcularValorTotal;
    function ToString: string; override;
    function Clone: TPedidoItem;
    
    // Propriedades
    property Id: Integer read FId write FId;
    property NumeroPedido: Integer read FNumeroPedido write FNumeroPedido;
    property CodigoProduto: Integer read FCodigoProduto write FCodigoProduto;
    property Quantidade: Currency read FQuantidade write FQuantidade;
    property ValorUnitario: Currency read FValorUnitario write FValorUnitario;
    property ValorTotal: Currency read FValorTotal write FValorTotal;
    property DescricaoProduto: string read FDescricaoProduto write FDescricaoProduto;
  end;

implementation

{ TPedido }

constructor TPedido.Create;
begin
  inherited Create;
  FNumeroPedido  := 0;
  FDataEmissao   := Date;
  FCodigoCliente := 0;
  FValorTotal    := 0;
  FNomeCliente   := '';
end;

destructor TPedido.Destroy;
begin
  inherited Destroy;
end;

function TPedido.ValidarDados: Boolean;
begin
  Result := (FCodigoCliente > 0) and (FDataEmissao > 0);
end;

function TPedido.ObterMensagemErro: string;
begin
  Result := '';
  
  if FCodigoCliente <= 0 then
    Result := Result + 'Código do cliente deve ser informado.' + sLineBreak;
    
  if FDataEmissao <= 0 then
    Result := Result + 'Data de emissão deve ser informada.' + sLineBreak;
    
  Result := Trim(Result);
end;

function TPedido.ToString: string;
begin
  Result := Format('Pedido: %d - Cliente: %d - Data: %s - Valor: %s',
    [FNumeroPedido, FCodigoCliente, DateToStr(FDataEmissao), CurrToStr(FValorTotal)]);
end;

function TPedido.Clone: TPedido;
begin
  Result               := TPedido.Create;
  Result.NumeroPedido  := Self.NumeroPedido;
  Result.DataEmissao   := Self.DataEmissao;
  Result.CodigoCliente := Self.CodigoCliente;
  Result.ValorTotal    := Self.ValorTotal;
  Result.NomeCliente   := Self.NomeCliente;
end;

{ TPedidoItem }

constructor TPedidoItem.Create;
begin
  inherited Create;
  FId               := 0;
  FNumeroPedido     := 0;
  FCodigoProduto    := 0;
  FQuantidade       := 0;
  FValorUnitario    := 0;
  FValorTotal       := 0;
  FDescricaoProduto := '';
end;

destructor TPedidoItem.Destroy;
begin
  inherited Destroy;
end;

function TPedidoItem.ValidarDados: Boolean;
begin
  Result := (FCodigoProduto > 0) and (FQuantidade > 0) and (FValorUnitario > 0);
end;

function TPedidoItem.ObterMensagemErro: string;
begin
  Result := '';
  
  if FCodigoProduto <= 0 then
    Result := Result + 'Código do produto deve ser informado.' + sLineBreak;
    
  if FQuantidade <= 0 then
    Result := Result + 'Quantidade deve ser maior que zero.' + sLineBreak;
    
  if FValorUnitario <= 0 then
    Result := Result + 'Valor unitário deve ser maior que zero.' + sLineBreak;
    
  Result := Trim(Result);
end;

procedure TPedidoItem.CalcularValorTotal;
begin
  FValorTotal := FQuantidade * FValorUnitario;
end;

function TPedidoItem.ToString: string;
begin
  Result := Format('Item: %d - Produto: %d - Qtd: %s - Vlr Unit: %s - Vlr Total: %s',
    [FId, FCodigoProduto, CurrToStr(FQuantidade), CurrToStr(FValorUnitario), CurrToStr(FValorTotal)]);
end;

function TPedidoItem.Clone: TPedidoItem;
begin
  Result                  := TPedidoItem.Create;
  Result.Id               := Self.Id;
  Result.NumeroPedido     := Self.NumeroPedido;
  Result.CodigoProduto    := Self.CodigoProduto;
  Result.Quantidade       := Self.Quantidade;
  Result.ValorUnitario    := Self.ValorUnitario;
  Result.ValorTotal       := Self.ValorTotal;
  Result.DescricaoProduto := Self.DescricaoProduto;
end;

end.