unit ProdutoController;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.Controls,
  Winapi.Windows,
  IProdutoServ,
  Produto;

type
  TProdutoController = class
  private
    FProdutoService: IProdutoService;
    
    procedure TratarExcecao(const E: Exception; const AOperacao: string);
    function ConfirmarOperacao(const AMensagem: string): Boolean;
    procedure ExibirMensagem(const AMensagem: string; const ATipo: TMsgDlgType = mtInformation);
    
  public
    constructor Create(AProdutoService: IProdutoService);
    destructor Destroy; override;
    
    // Operações de consulta
    function CarregarTodosProdutos: TObjectList<TProduto>;
    function BuscarProdutoPorCodigo(const ACodigo: Integer): TProduto;
    function PesquisarProdutos(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
    
    // Operações de validação
    function ValidarProduto(const AProduto: TProduto): Boolean;
    function ProdutoExiste(const ACodigo: Integer): Boolean;
    
    // Métodos utilitários para a View
    procedure ExibirErroValidacao(const AErros: string);
    procedure ExibirSucesso(const AMensagem: string);
    procedure ExibirInformacao(const AMensagem: string);
    
    // Formatação de dados para exibição
    function FormatarProdutoParaExibicao(const AProduto: TProduto): string;
    function FormatarListaProdutosParaLog(const AProdutos: TObjectList<TProduto>): string;
  end;

implementation

uses
  System.StrUtils;

{ TProdutoController }

constructor TProdutoController.Create(AProdutoService: IProdutoService);
begin
  inherited Create;
  if not Assigned(AProdutoService) then
    raise Exception.Create('ProdutoService não pode ser nulo');
    
  FProdutoService := AProdutoService;
end;

destructor TProdutoController.Destroy;
begin
  FProdutoService := nil;
  inherited Destroy;
end;

function TProdutoController.CarregarTodosProdutos: TObjectList<TProduto>;
begin
  Result := nil;
  try
    Result := FProdutoService.BuscarTodos;
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'Carregar Todos os Produtos');
      if Assigned(Result) then
        Result.Free;
      Result := nil;
    end;
  end;
end;

function TProdutoController.BuscarProdutoPorCodigo(const ACodigo: Integer): TProduto;
begin
  Result := nil;
  try
    if ACodigo <= 0 then
    begin
      ExibirErroValidacao('Código deve ser maior que zero');
      Exit;
    end;
    
    Result := FProdutoService.BuscarPorCodigo(ACodigo);
    
    if not Assigned(Result) then
      ExibirInformacao(Format('Produto com código %d não encontrado', [ACodigo]));
      
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'Buscar Produto por Código');
      Result := nil;
    end;
  end;
end;

function TProdutoController.PesquisarProdutos(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
var
  CodigoTrimmed, DescricaoTrimmed: string;
begin
  Result := nil;
  try
    CodigoTrimmed := Trim(ACodigo);
    DescricaoTrimmed := Trim(ADescricao);
    
    // Validar se pelo menos um parâmetro foi informado
    if (CodigoTrimmed = '') and (DescricaoTrimmed = '') then
    begin
      ExibirErroValidacao('Informe pelo menos um critério de pesquisa (Código ou Descrição)');
      Exit;
    end;
    
    // Validar código se informado
    if (CodigoTrimmed <> '') and (StrToIntDef(CodigoTrimmed, 0) <= 0) then
    begin
      ExibirErroValidacao('Código deve ser um número válido maior que zero');
      Exit;
    end;
    
    Result := FProdutoService.BuscarComFiltros(CodigoTrimmed, DescricaoTrimmed);
    
    if Assigned(Result) and (Result.Count = 0) then
      ExibirInformacao('Nenhum produto encontrado com os critérios informados');
      
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'Pesquisar Produtos');
      if Assigned(Result) then
        Result.Free;
      Result := nil;
    end;
  end;
end;

function TProdutoController.ValidarProduto(const AProduto: TProduto): Boolean;
var
  ErrosValidacao: string;
begin
  Result := False;
  
  try
    if not Assigned(AProduto) then
    begin
      ExibirErroValidacao('Produto não pode ser nulo');
      Exit;
    end;
    
    if not AProduto.IsValid then
    begin
      ErrosValidacao := AProduto.GetValidationErrors;
      ExibirErroValidacao(ErrosValidacao);
      Exit;
    end;
    
    Result := True;
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'Validar Produto');
      Result := False;
    end;
  end;
end;

function TProdutoController.ProdutoExiste(const ACodigo: Integer): Boolean;
begin
  Result := False;
  try
    if ACodigo <= 0 then
      Exit;
      
    Result := FProdutoService.ProdutoExiste(ACodigo);
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'Verificar Existência do Produto');
      Result := False;
    end;
  end;
end;

procedure TProdutoController.ExibirErroValidacao(const AErros: string);
begin
  ExibirMensagem('Erro de Validação:' + sLineBreak + sLineBreak + AErros, mtError);
end;

procedure TProdutoController.ExibirSucesso(const AMensagem: string);
begin
  ExibirMensagem(AMensagem, mtInformation);
end;

procedure TProdutoController.ExibirInformacao(const AMensagem: string);
begin
  ExibirMensagem(AMensagem, mtInformation);
end;

function TProdutoController.FormatarProdutoParaExibicao(const AProduto: TProduto): string;
begin
  Result := '';
  
  if not Assigned(AProduto) then
  begin
    Result := 'Produto não informado';
    Exit;
  end;
  
  try
    Result := Format('Código: %d' + sLineBreak +
                    'Descrição: %s' + sLineBreak +
                    'Preço de Venda: R$ %.2f',
                    [AProduto.Codigo, AProduto.Descricao, AProduto.PrecoVenda]);
  except
    on E: Exception do
      Result := 'Erro ao formatar produto: ' + E.Message;
  end;
end;

function TProdutoController.FormatarListaProdutosParaLog(const AProdutos: TObjectList<TProduto>): string;
var
  I: Integer;
  Produto: TProduto;
begin
  Result := '';
  
  if not Assigned(AProdutos) then
  begin
    Result := 'Lista de produtos não informada';
    Exit;
  end;
  
  try
    Result := Format('Total de produtos: %d', [AProdutos.Count]);
    
    for I := 0 to AProdutos.Count - 1 do
    begin
      Produto := AProdutos[I];
      if Assigned(Produto) then
      begin
        Result := Result + sLineBreak +
                 Format('%d. %s - R$ %.2f', [Produto.Codigo, Produto.Descricao, Produto.PrecoVenda]);
      end;
    end;
  except
    on E: Exception do
      Result := 'Erro ao formatar lista de produtos: ' + E.Message;
  end;
end;

procedure TProdutoController.TratarExcecao(const E: Exception; const AOperacao: string);
var
  MensagemCompleta: string;
begin
  MensagemCompleta := Format('Erro na operação: %s' + sLineBreak + sLineBreak +
                            'Detalhes: %s', [AOperacao, E.Message]);
  ExibirMensagem(MensagemCompleta, mtError);
end;

function TProdutoController.ConfirmarOperacao(const AMensagem: string): Boolean;
begin
  Result := MessageDlg(AMensagem, mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

procedure TProdutoController.ExibirMensagem(const AMensagem: string; const ATipo: TMsgDlgType);
begin
  try
    MessageDlg(AMensagem, ATipo, [mbOK], 0);
  except
    on E: Exception do
    begin
      // Em caso de erro ao exibir mensagem, tentar mostrar no console ou log
      OutputDebugString(PChar('Erro ao exibir mensagem: ' + E.Message));
    end;
  end;
end;

end.