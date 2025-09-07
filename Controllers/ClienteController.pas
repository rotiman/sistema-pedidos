unit ClienteController;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Vcl.Forms,
  Vcl.Dialogs,
  Winapi.Windows,
  IClienteServ,
  Cliente;

type
  TClienteController = class
  private
    FClienteService: IClienteService;
    
    procedure TratarExcecao(const E: Exception; const AOperacao: string);
    function ConfirmarOperacao(const AMensagem: string): Boolean;
    procedure ExibirMensagem(const AMensagem: string; const ATipo: TMsgDlgType = mtInformation);
    
  public
    constructor Create(AClienteService: IClienteService);
    destructor Destroy; override;
    
    // Operações de consulta
    function CarregarTodosClientes: TObjectList<TCliente>;
    function BuscarClientePorCodigo(const ACodigo: Integer): TCliente;
    function PesquisarClientes(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
    
    // Operações de validação
    function ValidarCliente(const ACliente: TCliente): Boolean;
    function ClienteExiste(const ACodigo: Integer): Boolean;
    
    // Métodos utilitários para a View
    procedure ExibirErroValidacao(const AErros: string);
    procedure ExibirSucesso(const AMensagem: string);
    procedure ExibirInformacao(const AMensagem: string);
    
    // Formatação de dados para exibição
    function FormatarClienteParaExibicao(const ACliente: TCliente): string;
    function FormatarListaClientesParaLog(const AClientes: TObjectList<TCliente>): string;
  end;

implementation

uses
  System.StrUtils;

{ TClienteController }

constructor TClienteController.Create(AClienteService: IClienteService);
begin
  inherited Create;
  if not Assigned(AClienteService) then
    raise Exception.Create('ClienteService não pode ser nulo');
    
  FClienteService := AClienteService;
end;

destructor TClienteController.Destroy;
begin
  FClienteService := nil;
  inherited Destroy;
end;

function TClienteController.CarregarTodosClientes: TObjectList<TCliente>;
begin
  Result := nil;
  
  try
    Result := FClienteService.BuscarTodos;
    
    if not Assigned(Result) or (Result.Count = 0) then
      ExibirInformacao('Nenhum cliente encontrado no sistema.');
      
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'carregar todos os clientes');
      if Assigned(Result) then
        FreeAndNil(Result);
    end;
  end;
end;

function TClienteController.BuscarClientePorCodigo(const ACodigo: Integer): TCliente;
begin
  Result := nil;
  
  try
    if ACodigo <= 0 then
    begin
      ExibirErroValidacao('Código do cliente deve ser maior que zero.');
      Exit;
    end;
    
    Result := FClienteService.BuscarPorCodigo(ACodigo);
    
    if not Assigned(Result) then
      ExibirInformacao(Format('Cliente com código %d não foi encontrado.', [ACodigo]));
      
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'buscar cliente por código');
      Result := nil;
    end;
  end;
end;

function TClienteController.PesquisarClientes(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
var
  CodigoLimpo, NomeLimpo: string;
begin
  Result := nil;
  
  try
    CodigoLimpo := Trim(ACodigo);
    NomeLimpo   := Trim(ANome);
    
    // Validação básica
    if (CodigoLimpo = '') and (NomeLimpo = '') then
    begin
      ExibirErroValidacao('Informe pelo menos um critério de pesquisa (código ou nome).');
      Exit;
    end;
    
    Result := FClienteService.BuscarComFiltros(CodigoLimpo, NomeLimpo);
    
    if not Assigned(Result) or (Result.Count = 0) then
    begin
      ExibirInformacao('Nenhum cliente encontrado com os critérios informados.');
      if Assigned(Result) then
        FreeAndNil(Result);
    end;
    
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'pesquisar clientes');
      if Assigned(Result) then
        FreeAndNil(Result);
    end;
  end;
end;

function TClienteController.ValidarCliente(const ACliente: TCliente): Boolean;
var
  ErrosValidacao: string;
begin
  Result := False;
  
  try
    // Validação básica inline
    if not Assigned(ACliente) then
      ErrosValidacao := 'Cliente não pode ser nulo'
    else if ACliente.Codigo <= 0 then
      ErrosValidacao := 'Código do cliente deve ser maior que zero'
    else if Trim(ACliente.Nome) = '' then
      ErrosValidacao := 'Nome do cliente é obrigatório';
    
    if ErrosValidacao <> '' then
    begin
      ExibirErroValidacao(ErrosValidacao);
      Exit;
    end;
    
    Result := True;
    
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'validar cliente');
      Result := False;
    end;
  end;
end;

function TClienteController.ClienteExiste(const ACodigo: Integer): Boolean;
var
  ClienteExistente: TCliente;
begin
  Result := False;
  
  try
    ClienteExistente := FClienteService.BuscarPorCodigo(ACodigo);
    if Assigned(ClienteExistente) then
    begin
      ClienteExistente.Free;
      Result := True;
    end
    else
      Result := False;
  except
    on E: Exception do
    begin
      TratarExcecao(E, 'verificar existência do cliente');
      Result := False;
    end;
  end;
end;

procedure TClienteController.ExibirErroValidacao(const AErros: string);
begin
  ExibirMensagem('Erro de Validação:' + sLineBreak + sLineBreak + AErros, mtError);
end;

procedure TClienteController.ExibirSucesso(const AMensagem: string);
begin
  ExibirMensagem(AMensagem, mtInformation);
end;

procedure TClienteController.ExibirInformacao(const AMensagem: string);
begin
  ExibirMensagem(AMensagem, mtInformation);
end;

function TClienteController.FormatarClienteParaExibicao(const ACliente: TCliente): string;
begin
  if not Assigned(ACliente) then
  begin
    Result := 'Cliente não informado';
    Exit;
  end;
  
  Result := Format('Código: %d' + sLineBreak +
                   'Nome: %s' + sLineBreak +
                   'Cidade: %s' + sLineBreak +
                   'UF: %s' ,
                   [ACliente.Codigo,
                    ACliente.Nome,
                    IfThen(ACliente.Cidade <> '', ACliente.Cidade, 'Não informada'),
                    IfThen(ACliente.UF <> '', ACliente.UF, '')]);
end;

function TClienteController.FormatarListaClientesParaLog(const AClientes: TObjectList<TCliente>): string;
var
  Cliente: TCliente;
  I: Integer;
begin
  if not Assigned(AClientes) or (AClientes.Count = 0) then
  begin
    Result := 'Nenhum cliente na lista';
    Exit;
  end;
  
  Result := Format('Lista com %d cliente(s):' + sLineBreak, [AClientes.Count]);
  
  for I := 0 to AClientes.Count - 1 do
  begin
    Cliente := AClientes[I];
    if Assigned(Cliente) then
      Result := Result + Format('  %d. %s (%s)' + sLineBreak, 
                               [I + 1, Cliente.Nome, Cliente.Cidade]);
  end;
end;

procedure TClienteController.TratarExcecao(const E: Exception; const AOperacao: string);
var
  MensagemCompleta: string;
begin
  MensagemCompleta := Format('Erro ao %s:' + sLineBreak + sLineBreak + '%s', 
                            [AOperacao, E.Message]);
  
  {$IFDEF DEBUG}
  // Em modo debug, mostrar stack trace
  MensagemCompleta := MensagemCompleta + sLineBreak + sLineBreak + 
                     'Stack Trace:' + sLineBreak + E.StackTrace;
  {$ENDIF}
  
  ExibirMensagem(MensagemCompleta, mtError);
end;

function TClienteController.ConfirmarOperacao(const AMensagem: string): Boolean;
begin
  Result := MessageDlg(AMensagem, mtConfirmation, [mbYes, mbNo], 0) = IDYES;
end;

procedure TClienteController.ExibirMensagem(const AMensagem: string; const ATipo: TMsgDlgType);
begin
  MessageDlg(AMensagem, ATipo, [mbOK], 0);
end;

end.