unit ClienteRepository;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  IClienteRepo,
  Cliente;

type
  TClienteRepository = class(TInterfacedObject, IClienteRepository)
  private
    FConnection: TFDConnection;
    
    function CreateClienteFromDataSet(ADataSet: TDataSet): TCliente;
    function ExecuteQuery(const ASQL: string; AParams: array of Variant): TFDQuery;
    procedure SetQueryParams(AQuery: TFDQuery; AParams: array of Variant);
    
  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;
    
    // Implementação da interface IClienteRepository
    function BuscarTodos: TObjectList<TCliente>;
    function BuscarPorCodigo(const ACodigo: Integer): TCliente;
    function BuscarPorNome(const ANome: string): TObjectList<TCliente>;
    function BuscarComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
    function Inserir(const ACliente: TCliente): Boolean;
    function Atualizar(const ACliente: TCliente): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function Existe(const ACodigo: Integer): Boolean;
  end;

implementation

uses
  System.Variants;

{ TClienteRepository }

constructor TClienteRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  if not Assigned(AConnection) then
    raise Exception.Create('Conexão não pode ser nula');
    
  FConnection := AConnection;
end;

destructor TClienteRepository.Destroy;
begin
  // FConnection é gerenciada externamente, não liberamos aqui
  inherited Destroy;
end;

function TClienteRepository.CreateClienteFromDataSet(ADataSet: TDataSet): TCliente;
begin
  if ADataSet.IsEmpty then
  begin
    Result := nil;
    Exit;
  end;
  
  Result := TCliente.Create;
  try
    Result.Codigo := ADataSet.FieldByName('codigo').AsInteger;
    Result.Nome   := ADataSet.FieldByName('nome').AsString;
    Result.Cidade := ADataSet.FieldByName('cidade').AsString;
    Result.UF     := ADataSet.FieldByName('uf').AsString;
  except
    Result.Free;
    raise;
  end;
end;

function TClienteRepository.ExecuteQuery(const ASQL: string; AParams: array of Variant): TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := FConnection;
    Result.SQL.Text := ASQL;
    SetQueryParams(Result, AParams);
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure TClienteRepository.SetQueryParams(AQuery: TFDQuery; AParams: array of Variant);
var
  I: Integer;
begin
  for I := 0 to High(AParams) do
  begin
    if I < AQuery.Params.Count then
      AQuery.Params[I].Value := AParams[I];
  end;
end;

function TClienteRepository.BuscarTodos: TObjectList<TCliente>;
var
  Query: TFDQuery;
  Cliente: TCliente;
begin
  Result := TObjectList<TCliente>.Create(True);
  
  Query := ExecuteQuery(
    'SELECT codigo, nome, cidade, uf ' +
    'FROM clientes ' +
    //'WHERE 1 = 1 ' +
    'ORDER BY nome', []);
  
  try
    while not Query.Eof do
    begin
      Cliente := CreateClienteFromDataSet(Query);
      if Assigned(Cliente) then
        Result.Add(Cliente);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TClienteRepository.BuscarPorCodigo(const ACodigo: Integer): TCliente;
var
  Query: TFDQuery;
begin
  Query := ExecuteQuery(
    'SELECT codigo, nome, cidade, uf ' +
    'FROM clientes ' +
    'WHERE codigo = ?', [ACodigo]);
  
  try
    Result := CreateClienteFromDataSet(Query);
  finally
    Query.Free;
  end;
end;

function TClienteRepository.BuscarPorNome(const ANome: string): TObjectList<TCliente>;
var
  Query: TFDQuery;
  Cliente: TCliente;
begin
  Result := TObjectList<TCliente>.Create(True);
  
  Query := ExecuteQuery(
    'SELECT codigo, nome, cidade, uf ' +
    'FROM clientes ' +
    'WHERE nome LIKE ? ' +
    'ORDER BY nome', ['%' + ANome + '%']);
  
  try
    while not Query.Eof do
    begin
      Cliente := CreateClienteFromDataSet(Query);
      if Assigned(Cliente) then
        Result.Add(Cliente);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TClienteRepository.BuscarComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
var
  Query: TFDQuery;
  SQL: string;
  Params: TArray<Variant>;
  Cliente: TCliente;
begin
  Result := TObjectList<TCliente>.Create(True);
  
  SQL := 'SELECT codigo, nome, cidade, uf ' +
         'FROM clientes WHERE 1 = 1';
  
  SetLength(Params, 0);
  
  if Trim(ACodigo) <> '' then
  begin
    SQL := SQL + ' AND codigo = ?';
    SetLength(Params, Length(Params) + 1);
    Params[High(Params)] := StrToIntDef(ACodigo, 0);
  end;
  
  if Trim(ANome) <> '' then
  begin
    SQL := SQL + ' AND nome LIKE ?';
    SetLength(Params, Length(Params) + 1);
    Params[High(Params)] := '%' + ANome + '%';
  end;
  
  SQL := SQL + ' ORDER BY nome';
  
  Query := ExecuteQuery(SQL, Params);
  
  try
    while not Query.Eof do
    begin
      Cliente := CreateClienteFromDataSet(Query);
      if Assigned(Cliente) then
        Result.Add(Cliente);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TClienteRepository.Inserir(const ACliente: TCliente): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  if not Assigned(ACliente) or not ACliente.IsValid then
    Exit;
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text := 
      'INSERT INTO clientes (nome, cidade, uf, ) ' +
      'VALUES (?, ?, ?)';
    
    Query.Params[0].AsString := ACliente.Nome;
    Query.Params[1].AsString := ACliente.Cidade;
    Query.Params[2].AsString := ACliente.UF;
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
  finally
    Query.Free;
  end;
end;

function TClienteRepository.Atualizar(const ACliente: TCliente): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  if not Assigned(ACliente) or not ACliente.IsValid then
    Exit;
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text := 
      'UPDATE clientes SET nome = ?, cidade = ?, uf = ? WHERE codigo = ?';

    Query.Params[0].AsString := ACliente.Nome;
    Query.Params[1].AsString := ACliente.Cidade;
    Query.Params[2].AsString := ACliente.UF;
    Query.Params[3].AsInteger := ACliente.Codigo;

    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
  finally
    Query.Free;
  end;
end;

function TClienteRepository.Excluir(const ACodigo: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text := 'UPDATE clientes SET ativo = 0 WHERE codigo = ?';
    Query.Params[0].AsInteger := ACodigo;
    
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
  finally
    Query.Free;
  end;
end;

function TClienteRepository.Existe(const ACodigo: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Query := ExecuteQuery('SELECT COUNT(*) as total FROM clientes WHERE codigo = ?', [ACodigo]);
  
  try
    Result := Query.FieldByName('total').AsInteger > 0;
  finally
    Query.Free;
  end;
end;

end.