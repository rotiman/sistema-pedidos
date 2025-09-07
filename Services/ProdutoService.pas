unit ProdutoService;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  IProdutoServ,
  IProdutoRepo,
  Produto;

type
  TProdutoService = class(TInterfacedObject, IProdutoService)
  private
    FRepository: IProdutoRepository;
    
    function ValidarParametrosPesquisa(const ACodigo: string; const ADescricao: string): string;
    procedure LogOperacao(const AOperacao: string; const ADetalhes: string = '');
    
  public
    constructor Create(ARepository: IProdutoRepository);
    destructor Destroy; override;
    
    // Implementação da interface IProdutoService
    function BuscarTodos: TObjectList<TProduto>;
    function BuscarPorCodigo(const ACodigo: Integer): TProduto;
    function BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
    function BuscarComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
    function Inserir(const AProduto: TProduto): Boolean;
    function Atualizar(const AProduto: TProduto): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    
    // Métodos auxiliares
    function ListarTodosProdutos: TObjectList<TProduto>;
    function BuscarProdutoPorCodigo(const ACodigo: Integer): TProduto;
    function PesquisarProdutosPorDescricao(const ADescricao: string): TObjectList<TProduto>;
    function PesquisarProdutosComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
    function ValidarProduto(const AProduto: TProduto): string;
    function ProdutoExiste(const ACodigo: Integer): Boolean;
  end;

implementation

uses
  System.StrUtils;

{ TProdutoService }

constructor TProdutoService.Create(ARepository: IProdutoRepository);
begin
  inherited Create;
  if not Assigned(ARepository) then
    raise Exception.Create('Repository não pode ser nulo');
    
  FRepository := ARepository;
  LogOperacao('Serviço inicializado', 'ProdutoService criado com sucesso');
end;

destructor TProdutoService.Destroy;
begin
  LogOperacao('Serviço finalizado', 'ProdutoService destruído');
  FRepository := nil;
  inherited Destroy;
end;

function TProdutoService.BuscarTodos: TObjectList<TProduto>;
begin
  try
    LogOperacao('BuscarTodos', 'Iniciando busca de todos os produtos');
    Result := FRepository.BuscarTodos;
    LogOperacao('BuscarTodos', Format('Encontrados %d produtos', [Result.Count]));
  except
    on E: Exception do
    begin
      LogOperacao('BuscarTodos', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao buscar produtos: ' + E.Message);
    end;
  end;
end;

function TProdutoService.BuscarPorCodigo(const ACodigo: Integer): TProduto;
begin
  try
    if ACodigo <= 0 then
      raise Exception.Create('Código deve ser maior que zero');
      
    LogOperacao('BuscarPorCodigo', Format('Buscando produto com código: %d', [ACodigo]));
    Result := FRepository.BuscarPorCodigo(ACodigo);
    
    if Assigned(Result) then
      LogOperacao('BuscarPorCodigo', 'Produto encontrado')
    else
      LogOperacao('BuscarPorCodigo', 'Produto não encontrado');
  except
    on E: Exception do
    begin
      LogOperacao('BuscarPorCodigo', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao buscar produto por código: ' + E.Message);
    end;
  end;
end;

function TProdutoService.BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
var
  DescricaoTrimmed: string;
begin
  try
    DescricaoTrimmed := Trim(ADescricao);
    if DescricaoTrimmed = '' then
      raise Exception.Create('Descrição não pode estar vazia');
      
    LogOperacao('BuscarPorDescricao', Format('Buscando produtos com descrição: %s', [DescricaoTrimmed]));
    Result := FRepository.BuscarPorDescricao(DescricaoTrimmed);
    LogOperacao('BuscarPorDescricao', Format('Encontrados %d produtos', [Result.Count]));
  except
    on E: Exception do
    begin
      LogOperacao('BuscarPorDescricao', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao buscar produtos por descrição: ' + E.Message);
    end;
  end;
end;

function TProdutoService.BuscarComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
var
  ErroValidacao: string;
begin
  try
    ErroValidacao := ValidarParametrosPesquisa(ACodigo, ADescricao);
    if ErroValidacao <> '' then
      raise Exception.Create(ErroValidacao);
      
    LogOperacao('BuscarComFiltros', Format('Buscando com filtros - Código: %s, Descrição: %s', [ACodigo, ADescricao]));
    Result := FRepository.BuscarComFiltros(ACodigo, ADescricao);
    LogOperacao('BuscarComFiltros', Format('Encontrados %d produtos', [Result.Count]));
  except
    on E: Exception do
    begin
      LogOperacao('BuscarComFiltros', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao buscar produtos com filtros: ' + E.Message);
    end;
  end;
end;

function TProdutoService.Inserir(const AProduto: TProduto): Boolean;
var
  ErroValidacao: string;
begin
  Result := False;
  
  try
    if not Assigned(AProduto) then
      raise Exception.Create('Produto não pode ser nulo');
      
    ErroValidacao := ValidarProduto(AProduto);
    if ErroValidacao <> '' then
      raise Exception.Create(ErroValidacao);
      
    LogOperacao('Inserir', Format('Inserindo produto: %s', [AProduto.Descricao]));
    Result := FRepository.Inserir(AProduto);
    
    if Result then
      LogOperacao('Inserir', 'Produto inserido com sucesso')
    else
      LogOperacao('Inserir', 'Falha ao inserir produto');
  except
    on E: Exception do
    begin
      LogOperacao('Inserir', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao inserir produto: ' + E.Message);
    end;
  end;
end;

function TProdutoService.Atualizar(const AProduto: TProduto): Boolean;
var
  ErroValidacao: string;
begin
  Result := False;
  
  try
    if not Assigned(AProduto) then
      raise Exception.Create('Produto não pode ser nulo');
      
    if AProduto.Codigo <= 0 then
      raise Exception.Create('Código do produto deve ser maior que zero para atualização');
      
    if not ProdutoExiste(AProduto.Codigo) then
      raise Exception.Create('Produto não encontrado para atualização');
      
    ErroValidacao := ValidarProduto(AProduto);
    if ErroValidacao <> '' then
      raise Exception.Create(ErroValidacao);
      
    LogOperacao('Atualizar', Format('Atualizando produto código: %d', [AProduto.Codigo]));
    Result := FRepository.Atualizar(AProduto);
    
    if Result then
      LogOperacao('Atualizar', 'Produto atualizado com sucesso')
    else
      LogOperacao('Atualizar', 'Falha ao atualizar produto');
  except
    on E: Exception do
    begin
      LogOperacao('Atualizar', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao atualizar produto: ' + E.Message);
    end;
  end;
end;

function TProdutoService.Excluir(const ACodigo: Integer): Boolean;
begin
  Result := False;
  
  try
    if ACodigo <= 0 then
      raise Exception.Create('Código deve ser maior que zero');
      
    if not ProdutoExiste(ACodigo) then
      raise Exception.Create('Produto não encontrado para exclusão');
      
    LogOperacao('Excluir', Format('Excluindo produto código: %d', [ACodigo]));
    Result := FRepository.Excluir(ACodigo);
    
    if Result then
      LogOperacao('Excluir', 'Produto excluído com sucesso')
    else
      LogOperacao('Excluir', 'Falha ao excluir produto');
  except
    on E: Exception do
    begin
      LogOperacao('Excluir', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao excluir produto: ' + E.Message);
    end;
  end;
end;

// Métodos auxiliares

function TProdutoService.ListarTodosProdutos: TObjectList<TProduto>;
begin
  Result := BuscarTodos;
end;

function TProdutoService.BuscarProdutoPorCodigo(const ACodigo: Integer): TProduto;
begin
  Result := BuscarPorCodigo(ACodigo);
end;

function TProdutoService.PesquisarProdutosPorDescricao(const ADescricao: string): TObjectList<TProduto>;
begin
  Result := BuscarPorDescricao(ADescricao);
end;

function TProdutoService.PesquisarProdutosComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
begin
  Result := BuscarComFiltros(ACodigo, ADescricao);
end;

function TProdutoService.ValidarProduto(const AProduto: TProduto): string;
begin
  Result := '';
  
  if not Assigned(AProduto) then
  begin
    Result := 'Produto não pode ser nulo';
    Exit;
  end;
  
  if not AProduto.IsValid then
    Result := AProduto.GetValidationErrors;
end;

function TProdutoService.ProdutoExiste(const ACodigo: Integer): Boolean;
begin
  try
    Result := FRepository.Existe(ACodigo);
  except
    on E: Exception do
    begin
      LogOperacao('ProdutoExiste', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao verificar existência do produto: ' + E.Message);
    end;
  end;
end;

function TProdutoService.ValidarParametrosPesquisa(const ACodigo: string; const ADescricao: string): string;
var
  CodigoTrimmed, DescricaoTrimmed: string;
begin
  Result := '';
  
  CodigoTrimmed := Trim(ACodigo);
  DescricaoTrimmed := Trim(ADescricao);
  
  // Pelo menos um parâmetro deve ser informado
  if (CodigoTrimmed = '') and (DescricaoTrimmed = '') then
  begin
    Result := 'Pelo menos um filtro deve ser informado (Código ou Descrição)';
    Exit;
  end;
  
  // Validar código se informado
  if (CodigoTrimmed <> '') and (StrToIntDef(CodigoTrimmed, 0) <= 0) then
  begin
    Result := 'Código deve ser um número válido maior que zero';
    Exit;
  end;
end;

procedure TProdutoService.LogOperacao(const AOperacao: string; const ADetalhes: string);
begin
  // Implementação de log pode ser adicionada aqui
  // Por exemplo, gravar em arquivo, banco de dados, etc.
end;

end.