unit ClienteService;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  IClienteServ,
  IClienteRepo,
  Cliente;

type
  TClienteService = class(TInterfacedObject, IClienteService)
  private
    FRepository: IClienteRepository;
    
    function ValidarParametrosPesquisa(const ACodigo: string; const ANome: string): string;
    procedure LogOperacao(const AOperacao: string; const ADetalhes: string = '');
    
  public
    constructor Create(ARepository: IClienteRepository);
    destructor Destroy; override;
    
    // Implementação da interface IClienteService
    function BuscarTodos: TObjectList<TCliente>;
    function BuscarPorCodigo(const ACodigo: Integer): TCliente;
    function BuscarPorNome(const ANome: string): TObjectList<TCliente>;
    function BuscarComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
    function Inserir(const ACliente: TCliente): Boolean;
    function Atualizar(const ACliente: TCliente): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    
    // Métodos auxiliares
    function ListarTodosClientes: TObjectList<TCliente>;
    function BuscarClientePorCodigo(const ACodigo: Integer): TCliente;
    function PesquisarClientesPorNome(const ANome: string): TObjectList<TCliente>;
    function PesquisarClientesComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
    function ValidarCliente(const ACliente: TCliente): string;
    function ClienteExiste(const ACodigo: Integer): Boolean;
  end;

implementation

uses
  System.StrUtils;

{ TClienteService }

constructor TClienteService.Create(ARepository: IClienteRepository);
begin
  inherited Create;
  if not Assigned(ARepository) then
    raise Exception.Create('Repository não pode ser nulo');
    
  FRepository := ARepository;
end;

destructor TClienteService.Destroy;
begin
  FRepository := nil;
  inherited Destroy;
end;

function TClienteService.ListarTodosClientes: TObjectList<TCliente>;
begin
  try
    LogOperacao('ListarTodosClientes', 'Iniciando listagem de todos os clientes');
    
    Result := FRepository.BuscarTodos;
    
    if Assigned(Result) then
      LogOperacao('ListarTodosClientes', Format('Encontrados %d clientes', [Result.Count]))
    else
      LogOperacao('ListarTodosClientes', 'Nenhum cliente encontrado');
      
  except
    on E: Exception do
    begin
      LogOperacao('ListarTodosClientes', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao listar clientes: ' + E.Message);
    end;
  end;
end;

function TClienteService.BuscarClientePorCodigo(const ACodigo: Integer): TCliente;
begin
  try
    if ACodigo <= 0 then
      raise Exception.Create('Código do cliente deve ser maior que zero');
      
    LogOperacao('BuscarClientePorCodigo', Format('Buscando cliente com código: %d', [ACodigo]));
    
    Result := FRepository.BuscarPorCodigo(ACodigo);
    
    if Assigned(Result) then
      LogOperacao('BuscarClientePorCodigo', Format('Cliente encontrado: %s', [Result.Nome]))
    else
      LogOperacao('BuscarClientePorCodigo', 'Cliente não encontrado');
      
  except
    on E: Exception do
    begin
      LogOperacao('BuscarClientePorCodigo', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao buscar cliente: ' + E.Message);
    end;
  end;
end;

function TClienteService.PesquisarClientesPorNome(const ANome: string): TObjectList<TCliente>;
var
  NomeLimpo: string;
begin
  try
    NomeLimpo := Trim(ANome);
    
    if NomeLimpo = '' then
      raise Exception.Create('Nome para pesquisa não pode estar vazio');
      
    if Length(NomeLimpo) < 2 then
      raise Exception.Create('Nome para pesquisa deve ter pelo menos 2 caracteres');
      
    LogOperacao('PesquisarClientesPorNome', Format('Pesquisando clientes por nome: %s', [NomeLimpo]));
    
    Result := FRepository.BuscarPorNome(NomeLimpo);
    
    if Assigned(Result) then
      LogOperacao('PesquisarClientesPorNome', Format('Encontrados %d clientes', [Result.Count]))
    else
      LogOperacao('PesquisarClientesPorNome', 'Nenhum cliente encontrado');
      
  except
    on E: Exception do
    begin
      LogOperacao('PesquisarClientesPorNome', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao pesquisar clientes por nome: ' + E.Message);
    end;
  end;
end;

function TClienteService.PesquisarClientesComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
var
  ErroValidacao: string;
begin
  try
    ErroValidacao := ValidarParametrosPesquisa(ACodigo, ANome);
    if ErroValidacao <> '' then
      raise Exception.Create(ErroValidacao);
      
    LogOperacao('PesquisarClientesComFiltros', 
      Format('Pesquisando com filtros - Código: %s, Nome: %s', [ACodigo, ANome]));
    
    Result := FRepository.BuscarComFiltros(ACodigo, ANome);
    
    if Assigned(Result) then
      LogOperacao('PesquisarClientesComFiltros', Format('Encontrados %d clientes', [Result.Count]))
    else
      LogOperacao('PesquisarClientesComFiltros', 'Nenhum cliente encontrado');
      
  except
    on E: Exception do
    begin
      LogOperacao('PesquisarClientesComFiltros', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao pesquisar clientes: ' + E.Message);
    end;
  end;
end;

function TClienteService.ValidarCliente(const ACliente: TCliente): string;
begin
  Result := '';
  
  if not Assigned(ACliente) then
  begin
    Result := 'Cliente não pode ser nulo';
    Exit;
  end;
  
  // Usar validação da própria entidade
  Result := ACliente.GetValidationErrors;
  
  // Validações de negócio adicionais
  if (Result = '') and (ACliente.Codigo > 0) then
  begin
    if ClienteExiste(ACliente.Codigo) then
      Result := 'Já existe um cliente com este código';
  end;
end;

function TClienteService.ClienteExiste(const ACodigo: Integer): Boolean;
begin
  try
    if ACodigo <= 0 then
    begin
      Result := False;
      Exit;
    end;
    
    Result := FRepository.Existe(ACodigo);
    
  except
    on E: Exception do
    begin
      LogOperacao('ClienteExiste', 'Erro: ' + E.Message);
      raise Exception.Create('Erro ao verificar existência do cliente: ' + E.Message);
    end;
  end;
end;

function TClienteService.ValidarParametrosPesquisa(const ACodigo: string; const ANome: string): string;
var
  CodigoLimpo, NomeLimpo: string;
begin
  Result := '';
  
  CodigoLimpo := Trim(ACodigo);
  NomeLimpo := Trim(ANome);
  
  // Pelo menos um parâmetro deve ser informado
  if (CodigoLimpo = '') and (NomeLimpo = '') then
  begin
    Result := 'Pelo menos um critério de pesquisa deve ser informado';
    Exit;
  end;
  
  // Validar código se informado
  if CodigoLimpo <> '' then
  begin
    if StrToIntDef(CodigoLimpo, 0) <= 0 then
    begin
      Result := 'Código deve ser um número válido maior que zero';
      Exit;
    end;
  end;
  
  // Validar nome se informado
  if NomeLimpo <> '' then
  begin
    if Length(NomeLimpo) < 2 then
    begin
      Result := 'Nome deve ter pelo menos 2 caracteres';
      Exit;
    end;
    
    if Length(NomeLimpo) > 100 then
    begin
      Result := 'Nome não pode ter mais de 100 caracteres';
      Exit;
    end;
  end;
end;

procedure TClienteService.LogOperacao(const AOperacao: string; const ADetalhes: string);
begin
  // Implementação simples de log
  // Em um sistema real, isso seria direcionado para um sistema de log apropriado
end;

// Implementações da interface IClienteService
function TClienteService.BuscarTodos: TObjectList<TCliente>;
begin
  Result := ListarTodosClientes;
end;

function TClienteService.BuscarPorCodigo(const ACodigo: Integer): TCliente;
begin
  Result := BuscarClientePorCodigo(ACodigo);
end;

function TClienteService.BuscarPorNome(const ANome: string): TObjectList<TCliente>;
begin
  Result := PesquisarClientesPorNome(ANome);
end;

function TClienteService.BuscarComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
begin
  Result := PesquisarClientesComFiltros(ACodigo, ANome);
end;

function TClienteService.Inserir(const ACliente: TCliente): Boolean;
begin
  try
    Result := FRepository.Inserir(ACliente);
  except
    on E: Exception do
    begin
      LogOperacao('Erro ao inserir cliente', E.Message);
      Result := False;
    end;
  end;
end;

function TClienteService.Atualizar(const ACliente: TCliente): Boolean;
begin
  try
    Result := FRepository.Atualizar(ACliente);
  except
    on E: Exception do
    begin
      LogOperacao('Erro ao atualizar cliente', E.Message);
      Result := False;
    end;
  end;
end;

function TClienteService.Excluir(const ACodigo: Integer): Boolean;
begin
  try
    Result := FRepository.Excluir(ACodigo);
  except
    on E: Exception do
    begin
      LogOperacao('Erro ao excluir cliente', E.Message);
      Result := False;
    end;
  end;
end;

end.