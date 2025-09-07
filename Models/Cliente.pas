unit Cliente;

interface

uses
  System.SysUtils;

type
  TCliente = class
  private
    FCodigo: Integer;
    FNome: string;
    FCidade: string;
    FUF: string;

    procedure SetNome(const Value: string);

  public
    constructor Create; overload;
    constructor Create(const ACodigo: Integer; const ANome: string); overload;
    destructor Destroy; override;

    // Métodos de validação
    function IsValid: Boolean;
    function GetValidationErrors: string;

    // Métodos utilitários
    function ToString: string; override;
    function ToJSON: string;

    // Properties com validação
    property Codigo: Integer read FCodigo write FCodigo;
    property Nome: string read FNome write SetNome;
    property Cidade: string read FCidade write FCidade;
    property UF: string read FUF write FUF;

  end;

implementation

uses
  System.RegularExpressions,
  System.JSON;

{ TCliente }

constructor TCliente.Create;
begin
  inherited Create;
  FCodigo := 0;
  FNome := '';
  FCidade := '';
  FUF := '';
end;

constructor TCliente.Create(const ACodigo: Integer; const ANome: string);
begin
  Create;
  FCodigo := ACodigo;
  SetNome(ANome);
end;

destructor TCliente.Destroy;
begin
  // Cleanup se necessário
  inherited Destroy;
end;

function TCliente.GetValidationErrors: string;
var
  Errors: TStringBuilder;
begin
  Errors := TStringBuilder.Create;
  try
    if Trim(FNome) = '' then
      Errors.AppendLine('Nome é obrigatório');

    if Length(Trim(FNome)) < 2 then
      Errors.AppendLine('Nome deve ter pelo menos 2 caracteres');

    Result := Errors.ToString;
  finally
    Errors.Free;
  end;
end;

function TCliente.IsValid: Boolean;
begin
  Result := Trim(GetValidationErrors) = '';
end;

procedure TCliente.SetNome(const Value: string);
begin
  FNome := Trim(Value);
end;

function TCliente.ToJSON: string;
var
  JSONObj: TJSONObject;
begin
  JSONObj := TJSONObject.Create;
  try
    JSONObj.AddPair('codigo', TJSONNumber.Create(FCodigo));
    JSONObj.AddPair('nome', FNome);
    JSONObj.AddPair('cidade', FCidade);
    JSONObj.AddPair('uf', FUF);

    Result := JSONObj.ToString;
  finally
    JSONObj.Free;
  end;
end;

function TCliente.ToString: string;
begin
  Result := Format('Cliente: %d - %s (%s)', [FCodigo, FNome, Cidade]);
end;

end.