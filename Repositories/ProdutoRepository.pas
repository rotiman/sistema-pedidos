unit ProdutoRepository;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  IProdutoRepo,
  Produto;

type
  TProdutoRepository = class(TInterfacedObject, IProdutoRepository)
  private
    FConnection: TFDConnection;
    
    function CreateProdutoFromDataSet(ADataSet: TDataSet): TProduto;
    function ExecuteQuery(const ASQL: string; AParams: array of Variant): TFDQuery;
    procedure SetQueryParams(AQuery: TFDQuery; AParams: array of Variant);
    
  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;
    
    // Implementação da interface IProdutoRepository
    function BuscarTodos: TObjectList<TProduto>;
    function BuscarPorCodigo(const ACodigo: Integer): TProduto;
    function BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
    function BuscarComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
    function Inserir(const AProduto: TProduto): Boolean;
    function Atualizar(const AProduto: TProduto): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function Existe(const ACodigo: Integer): Boolean;
  end;

implementation

uses
  System.Variants;

{ TProdutoRepository }

constructor TProdutoRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  if not Assigned(AConnection) then
    raise Exception.Create('Conexão não pode ser nula');
    
  FConnection := AConnection;
end;

destructor TProdutoRepository.Destroy;
begin
  inherited Destroy;
end;

function TProdutoRepository.CreateProdutoFromDataSet(ADataSet: TDataSet): TProduto;
begin
  if not Assigned(ADataSet) or ADataSet.IsEmpty then
  begin
    Result := nil;
    Exit;
  end;

  Result := TProduto.Create;
  try
    Result.Codigo := ADataSet.FieldByName('codigo').AsInteger;
    Result.Descricao := ADataSet.FieldByName('descricao').AsString;
    Result.PrecoVenda := ADataSet.FieldByName('preco_venda').AsCurrency;
  except
    Result.Free;
    raise;
  end;
end;

function TProdutoRepository.ExecuteQuery(const ASQL: string; AParams: array of Variant): TFDQuery;
var
  I: Integer;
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

procedure TProdutoRepository.SetQueryParams(AQuery: TFDQuery; AParams: array of Variant);
var
  I: Integer;
begin
  for I := 0 to High(AParams) do
  begin
    AQuery.Params[I].Value := AParams[I];
  end;
end;

function TProdutoRepository.BuscarTodos: TObjectList<TProduto>;
var
  Query: TFDQuery;
  Produto: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  
  Query := ExecuteQuery('SELECT codigo, descricao, preco_venda FROM produtos ORDER BY descricao', []);
  try
    while not Query.Eof do
    begin
      Produto := CreateProdutoFromDataSet(Query);
      if Assigned(Produto) then
        Result.Add(Produto);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.BuscarPorCodigo(const ACodigo: Integer): TProduto;
var
  Query: TFDQuery;
begin
  Result := nil;
  
  Query := ExecuteQuery('SELECT codigo, descricao, preco_venda FROM produtos WHERE codigo = ?', [ACodigo]);
  try
    if not Query.IsEmpty then
      Result := CreateProdutoFromDataSet(Query);
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
var
  Query: TFDQuery;
  Produto: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  
  Query := ExecuteQuery('SELECT codigo, descricao, preco_venda FROM produtos WHERE descricao LIKE ? ORDER BY descricao', ['%' + ADescricao + '%']);
  try
    while not Query.Eof do
    begin
      Produto := CreateProdutoFromDataSet(Query);
      if Assigned(Produto) then
        Result.Add(Produto);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.BuscarComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
var
  Query: TFDQuery;
  SQL: string;
  Params: TArray<Variant>;
  ParamCount: Integer;
  Produto: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  
  SQL := 'SELECT codigo, descricao, preco_venda FROM produtos WHERE 1=1';
  ParamCount := 0;
  SetLength(Params, 2); // Máximo de parâmetros possíveis
  
  // Filtro por código
  if Trim(ACodigo) <> '' then
  begin
    SQL := SQL + ' AND codigo = ?';
    Params[ParamCount] := StrToIntDef(ACodigo, 0);
    Inc(ParamCount);
  end;
  
  // Filtro por descrição
  if Trim(ADescricao) <> '' then
  begin
    SQL := SQL + ' AND descricao LIKE ?';
    Params[ParamCount] := '%' + ADescricao + '%';
    Inc(ParamCount);
  end;
  
  SQL := SQL + ' ORDER BY descricao';
  
  // Ajustar o tamanho do array de parâmetros
  SetLength(Params, ParamCount);
  
  Query := ExecuteQuery(SQL, Params);
  try
    while not Query.Eof do
    begin
      Produto := CreateProdutoFromDataSet(Query);
      if Assigned(Produto) then
        Result.Add(Produto);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.Inserir(const AProduto: TProduto): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  if not Assigned(AProduto) then
    raise Exception.Create('Produto não pode ser nulo');
    
  if not AProduto.IsValid then
    raise Exception.Create('Produto inválido: ' + AProduto.GetValidationErrors);
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text := 'INSERT INTO produtos (descricao, preco_venda) VALUES (?, ?)';
    Query.Params[0].Value := AProduto.Descricao;
    Query.Params[1].Value := AProduto.PrecoVenda;
    
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.Atualizar(const AProduto: TProduto): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  if not Assigned(AProduto) then
    raise Exception.Create('Produto não pode ser nulo');
    
  if not AProduto.IsValid then
    raise Exception.Create('Produto inválido: ' + AProduto.GetValidationErrors);
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text := 'UPDATE produtos SET descricao = ?, preco_venda = ? WHERE codigo = ?';
    Query.Params[0].Value := AProduto.Descricao;
    Query.Params[1].Value := AProduto.PrecoVenda;
    Query.Params[2].Value := AProduto.Codigo;
    
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.Excluir(const ACodigo: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text := 'DELETE FROM produtos WHERE codigo = ?';
    Query.Params[0].Value := ACodigo;
    
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
  finally
    Query.Free;
  end;
end;

function TProdutoRepository.Existe(const ACodigo: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  
  Query := ExecuteQuery('SELECT COUNT(*) as total FROM produtos WHERE codigo = ?', [ACodigo]);
  try
    Result := Query.FieldByName('total').AsInteger > 0;
  finally
    Query.Free;
  end;
end;

end.