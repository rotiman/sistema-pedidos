unit Produto;

interface

uses
  System.SysUtils,
  System.Classes;

type
  TProduto = class
  private
    FCodigo: Integer;
    FDescricao: string;
    FPrecoVenda: Currency;

    procedure SetDescricao(const Value: string);
    procedure SetPrecoVenda(const Value: Currency);

  public
    constructor Create; overload;
    constructor Create(const ACodigo: Integer; const ADescricao: string; const APrecoVenda: Currency); overload;
    destructor Destroy; override;

    // Métodos de validação
    function IsValid: Boolean;
    function GetValidationErrors: string;

    // Métodos utilitários
    function ToString: string; override;
    function ToJSON: string;

    // Properties com validação
    property Codigo: Integer read FCodigo write FCodigo;
    property Descricao: string read FDescricao write SetDescricao;
    property PrecoVenda: Currency read FPrecoVenda write SetPrecoVenda;

  end;

implementation

uses
  System.JSON;

{ TProduto }

constructor TProduto.Create;
begin
  inherited Create;
  FCodigo := 0;
  FDescricao := '';
  FPrecoVenda := 0;
end;

constructor TProduto.Create(const ACodigo: Integer; const ADescricao: string; const APrecoVenda: Currency);
begin
  Create;
  FCodigo := ACodigo;
  SetDescricao(ADescricao);
  SetPrecoVenda(APrecoVenda);
end;

destructor TProduto.Destroy;
begin
  inherited Destroy;
end;

function TProduto.GetValidationErrors: string;
var
  Errors: TStringList;
begin
  Errors := TStringList.Create;
  try
    if Trim(FDescricao) = '' then
      Errors.Add('Descrição é obrigatória');
      
    if Length(Trim(FDescricao)) > 100 then
      Errors.Add('Descrição não pode ter mais de 100 caracteres');
      
    if FPrecoVenda <= 0 then
      Errors.Add('Preço de venda deve ser maior que zero');
      
    Result := Errors.Text;
  finally
    Errors.Free;
  end;
end;

function TProduto.IsValid: Boolean;
begin
  Result := GetValidationErrors = '';
end;

procedure TProduto.SetDescricao(const Value: string);
begin
  FDescricao := Trim(Value);
end;

procedure TProduto.SetPrecoVenda(const Value: Currency);
begin
  if Value < 0 then
    raise Exception.Create('Preço de venda não pode ser negativo');
  FPrecoVenda := Value;
end;

function TProduto.ToJSON: string;
var
  JSONObj: TJSONObject;
begin
  JSONObj := TJSONObject.Create;
  try
    JSONObj.AddPair('codigo', TJSONNumber.Create(FCodigo));
    JSONObj.AddPair('descricao', FDescricao);
    JSONObj.AddPair('preco_venda', TJSONNumber.Create(FPrecoVenda));
    Result := JSONObj.ToString;
  finally
    JSONObj.Free;
  end;
end;

function TProduto.ToString: string;
begin
  Result := Format('Produto: %d - %s - R$ %.2f', [FCodigo, FDescricao, FPrecoVenda]);
end;

end.