unit uConsultaClientes;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Grids, Vcl.DBGrids, Data.DB, System.Generics.Collections,
  ClienteController, Cliente, DependencyManager;

type
  TfrmConsultaClientes = class(TForm)
    pnlTop: TPanel;
    pnlPesquisa: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    btnPesquisar: TButton;
    btnLimpar: TButton;
    pnlGrid: TPanel;
    dbgClientes: TDBGrid;
    pnlBottom: TPanel;
    lblTotal: TLabel;
    btnAtualizar: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure edtCodigoKeyPress(Sender: TObject; var Key: Char);
    procedure edtNomeKeyPress(Sender: TObject; var Key: Char);
    procedure dbgClientesDblClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FController: TClienteController;
    FClientes: TObjectList<TCliente>;
    
    procedure ConfigurarFormulario;
    procedure ConfigurarGrid;
    procedure ConfigurarEventos;
    procedure LimparPesquisa;
    procedure ExecutarPesquisa;
    procedure CarregarTodosClientes;
    procedure AtualizarContadorRegistros;
    procedure PopularGridComClientes(AClientes: TObjectList<TCliente>);
    procedure ExibirDetalhesCliente;
    function ValidarCamposPesquisa: Boolean;
    procedure FocarPrimeiroCampo;
    
  public
    { Public declarations }
  end;

var
  frmConsultaClientes: TfrmConsultaClientes;

implementation

uses
  uDataModule;

{$R *.dfm}

{ TfrmConsultaClientes }

procedure TfrmConsultaClientes.FormCreate(Sender: TObject);
begin
  try
    // Inicializar lista de clientes
    FClientes := nil;
    
    // Obter controller através do Dependency Manager
    FController := TDependencyManager.GetInstance.GetClienteController;
    
    // Configurar formulário
    ConfigurarFormulario;
    ConfigurarGrid;
    ConfigurarEventos;
    
  except
    on E: Exception do
    begin
      ShowMessage('Erro ao inicializar formulário: ' + E.Message);
      Close;
    end;
  end;
end;

procedure TfrmConsultaClientes.FormDestroy(Sender: TObject);
begin
  if Assigned(FClientes) then
    FreeAndNil(FClientes);
end;

procedure TfrmConsultaClientes.FormShow(Sender: TObject);
begin
  try
    // Carregar todos os clientes ao abrir o formulário
    CarregarTodosClientes;
    FocarPrimeiroCampo;
  except
    on E: Exception do
      ShowMessage('Erro ao carregar dados: ' + E.Message);
  end;
end;

procedure TfrmConsultaClientes.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_ESCAPE: Close;
    VK_F5: btnAtualizarClick(nil);
    VK_F3: 
    begin
      FocarPrimeiroCampo;
      Key := 0;
    end;
  end;
end;

procedure TfrmConsultaClientes.ConfigurarFormulario;
begin
  Caption     := 'Consulta de Clientes';
  Position    := poScreenCenter;
  WindowState := wsMaximized;
  KeyPreview  := True;

  // Configurar botões
  btnPesquisar.Caption := '&Pesquisar';
  btnLimpar.Caption    := '&Limpar';
  btnAtualizar.Caption := '&Atualizar (F5)';
  btnFechar.Caption    := '&Fechar';
  
  // Configurar hint dos botões
  btnPesquisar.Hint := 'Pesquisar clientes com os filtros informados';
  btnLimpar.Hint    := 'Limpar campos de pesquisa (F3)';
  btnAtualizar.Hint := 'Atualizar lista de clientes (F5)';
  btnFechar.Hint    := 'Fechar formulário (ESC)';
  
  // Habilitar hints
  btnPesquisar.ShowHint := True;
  btnLimpar.ShowHint    := True;
  btnAtualizar.ShowHint := True;
  btnFechar.ShowHint    := True;
end;

procedure TfrmConsultaClientes.ConfigurarGrid;
begin
  // Configurar propriedades do grid
  dbgClientes.DataSource := dmDados.dsClientes;
  dbgClientes.Options    := dbgClientes.Options + [dgRowSelect, dgAlwaysShowSelection];
  dbgClientes.ReadOnly   := True;
  
  // Configurar aparência
  dbgClientes.DefaultDrawing := True;
  dbgClientes.Font.Name      := 'Segoe UI';
  dbgClientes.Font.Size      := 9;
end;

procedure TfrmConsultaClientes.ConfigurarEventos;
begin
  // Configurar eventos de teclado para pesquisa rápida
  edtCodigo.OnKeyPress := edtCodigoKeyPress;
  edtNome.OnKeyPress   := edtNomeKeyPress;
end;

procedure TfrmConsultaClientes.btnPesquisarClick(Sender: TObject);
begin
  ExecutarPesquisa;
end;

procedure TfrmConsultaClientes.btnLimparClick(Sender: TObject);
begin
  LimparPesquisa;
end;

procedure TfrmConsultaClientes.btnAtualizarClick(Sender: TObject);
begin
  CarregarTodosClientes;
end;

procedure TfrmConsultaClientes.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmConsultaClientes.edtCodigoKeyPress(Sender: TObject; var Key: Char);
begin
  // Permitir apenas números
  if not CharInSet(Key, ['0'..'9', #8, #13]) then
    Key := #0;
    
  // Enter executa pesquisa
  if Key = #13 then
  begin
    Key := #0;
    ExecutarPesquisa;
  end;
end;

procedure TfrmConsultaClientes.edtNomeKeyPress(Sender: TObject; var Key: Char);
begin
  // Enter executa pesquisa
  if Key = #13 then
  begin
    Key := #0;
    ExecutarPesquisa;
  end;
end;

procedure TfrmConsultaClientes.dbgClientesDblClick(Sender: TObject);
begin
  ExibirDetalhesCliente;
end;

procedure TfrmConsultaClientes.LimparPesquisa;
begin
  edtCodigo.Clear;
  edtNome.Clear;
  FocarPrimeiroCampo;
  CarregarTodosClientes;
end;

procedure TfrmConsultaClientes.ExecutarPesquisa;
begin
  try
    if not ValidarCamposPesquisa then
      Exit;
      
    // Liberar lista anterior
    if Assigned(FClientes) then
      FreeAndNil(FClientes);
      
    // Executar pesquisa através do controller
    FClientes := FController.PesquisarClientes(edtCodigo.Text, edtNome.Text);
    
    // Popular grid com resultados
    PopularGridComClientes(FClientes);
    
    // Atualizar contador
    AtualizarContadorRegistros;
    
  except
    on E: Exception do
      ShowMessage('Erro ao executar pesquisa: ' + E.Message);
  end;
end;

procedure TfrmConsultaClientes.CarregarTodosClientes;
begin
  try
    // Usar o DataModule para carregar no grid
    dmDados.CarregarTodosClientes;
    
    // Atualizar contador
    AtualizarContadorRegistros;
    
  except
    on E: Exception do
      ShowMessage('Erro ao carregar clientes: ' + E.Message);
  end;
end;

procedure TfrmConsultaClientes.PopularGridComClientes(AClientes: TObjectList<TCliente>);
begin
  // Para pesquisas específicas, usar o DataModule para popular o grid
  if Assigned(AClientes) and (AClientes.Count > 0) then
  begin
    dmDados.PesquisarClientes(edtCodigo.Text, edtNome.Text);
  end
  else
  begin
    // Fechar query se não há resultados
    dmDados.qryClientes.Close;
  end;
end;

function TfrmConsultaClientes.ValidarCamposPesquisa: Boolean;
var
  CodigoLimpo, NomeLimpo: string;
begin
  Result := False;
  
  CodigoLimpo := Trim(edtCodigo.Text);
  NomeLimpo := Trim(edtNome.Text);
  
  // Pelo menos um campo deve estar preenchido
  if (CodigoLimpo = '') and (NomeLimpo = '') then
  begin
    ShowMessage('Informe pelo menos um critério de pesquisa.');
    FocarPrimeiroCampo;
    Exit;
  end;
  
  // Validar código se informado
  if (CodigoLimpo <> '') and (StrToIntDef(CodigoLimpo, 0) <= 0) then
  begin
    ShowMessage('Código deve ser um número válido.');
    edtCodigo.SetFocus;
    Exit;
  end;
  
  // Validar nome se informado
  if (NomeLimpo <> '') and (Length(NomeLimpo) < 2) then
  begin
    ShowMessage('Nome deve ter pelo menos 2 caracteres.');
    edtNome.SetFocus;
    Exit;
  end;
  
  Result := True;
end;

procedure TfrmConsultaClientes.AtualizarContadorRegistros;
var
  Total: Integer;
begin
  if dmDados.qryClientes.Active then
  begin
    Total := dmDados.qryClientes.RecordCount;
    if Total = 1 then
      lblTotal.Caption := '1 cliente encontrado'
    else
      lblTotal.Caption := Format('%d clientes encontrados', [Total]);
  end
  else
    lblTotal.Caption := 'Nenhum cliente encontrado';
end;

procedure TfrmConsultaClientes.ExibirDetalhesCliente;
var
  Cliente: TCliente;
  Codigo: Integer;
begin
  try
    if not dmDados.qryClientes.Active or dmDados.qryClientes.IsEmpty then
    begin
      ShowMessage('Nenhum cliente selecionado.');
      Exit;
    end;
    
    Codigo := dmDados.qryClientes.FieldByName('codigo').AsInteger;
    Cliente := FController.BuscarClientePorCodigo(Codigo);
    
    if Assigned(Cliente) then
    begin
      try
        ShowMessage(FController.FormatarClienteParaExibicao(Cliente));
      finally
        Cliente.Free;
      end;
    end;
    
  except
    on E: Exception do
      ShowMessage('Erro ao exibir detalhes: ' + E.Message);
  end;
end;

procedure TfrmConsultaClientes.FocarPrimeiroCampo;
begin
  if edtCodigo.CanFocus then
    edtCodigo.SetFocus;
end;

end.