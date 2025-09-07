unit uConsultaProdutos;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Grids, Vcl.DBGrids, Data.DB, System.Generics.Collections,
  ProdutoController, Produto, DependencyManager, uDataModule;

type
  TfrmConsultaProdutos = class(TForm)
    pnlTop: TPanel;
    pnlPesquisa: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblDescricao: TLabel;
    edtDescricao: TEdit;
    btnPesquisar: TButton;
    btnLimpar: TButton;
    pnlGrid: TPanel;
    dbgProdutos: TDBGrid;
    pnlBottom: TPanel;
    lblTotal: TLabel;
    btnFechar: TButton;
    btnAtualizar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure edtCodigoKeyPress(Sender: TObject; var Key: Char);
    procedure edtDescricaoKeyPress(Sender: TObject; var Key: Char);
    procedure dbgProdutosDblClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FController: TProdutoController;
    FProdutos: TObjectList<TProduto>;
    
    procedure ConfigurarFormulario;
    procedure ConfigurarGrid;
    procedure ConfigurarEventos;
    procedure LimparPesquisa;
    procedure ExecutarPesquisa;
    procedure CarregarTodosProdutos;
    procedure AtualizarContadorRegistros;
    procedure PopularGridComProdutos(AProdutos: TObjectList<TProduto>);
    procedure ExibirDetalhesProduto;
    function ValidarCamposPesquisa: Boolean;
    procedure FocarPrimeiroCampo;
    
  public
    { Public declarations }
  end;

var
  frmConsultaProdutos: TfrmConsultaProdutos;

implementation

{$R *.dfm}

{ TfrmConsultaProdutos }

procedure TfrmConsultaProdutos.FormCreate(Sender: TObject);
begin
  try
    // Inicializar lista de produtos
    FProdutos := nil;
    
    // Obter controller através do Dependency Manager
    FController := TDependencyManager.GetInstance.GetProdutoController;
    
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

procedure TfrmConsultaProdutos.FormDestroy(Sender: TObject);
begin
  if Assigned(FProdutos) then
    FreeAndNil(FProdutos);
end;

procedure TfrmConsultaProdutos.FormShow(Sender: TObject);
begin
  try
    // Carregar todos os produtos ao abrir o formulário
    CarregarTodosProdutos;
    FocarPrimeiroCampo;
  except
    on E: Exception do
      ShowMessage('Erro ao carregar dados: ' + E.Message);
  end;
end;

procedure TfrmConsultaProdutos.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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

procedure TfrmConsultaProdutos.ConfigurarFormulario;
begin
  Caption     := 'Consulta de Produtos';
  Position    := poScreenCenter;
  WindowState := wsMaximized;
  KeyPreview  := True;

  // Configurar botões
  btnPesquisar.Caption := '&Pesquisar';
  btnLimpar.Caption    := '&Limpar';
  btnAtualizar.Caption := '&Atualizar (F5)';
  btnFechar.Caption    := '&Fechar';
  
  // Configurar hint dos botões
  btnPesquisar.Hint := 'Pesquisar produtos com os filtros informados';
  btnLimpar.Hint    := 'Limpar campos de pesquisa (F3)';
  btnAtualizar.Hint := 'Atualizar lista de produtos (F5)';
  btnFechar.Hint    := 'Fechar formulário (ESC)';
  
  // Habilitar hints
  btnPesquisar.ShowHint := True;
  btnLimpar.ShowHint    := True;
  btnAtualizar.ShowHint := True;
  btnFechar.ShowHint    := True;
end;

procedure TfrmConsultaProdutos.ConfigurarGrid;
begin
  // Configurar propriedades do grid
  dbgProdutos.ReadOnly := True;
  dbgProdutos.Options  := dbgProdutos.Options + [dgRowSelect, dgAlwaysShowSelection];
  dbgProdutos.Options  := dbgProdutos.Options - [dgEditing];
  
  // Configurar DataSource
  if Assigned(dmDados) then
  begin
    dbgProdutos.DataSource := dmDados.dsProdutos;
  end;
end;

procedure TfrmConsultaProdutos.ConfigurarEventos;
begin
  // Configurar eventos de teclas para pesquisa rápida
  edtCodigo.OnKeyPress    := edtCodigoKeyPress;
  edtDescricao.OnKeyPress := edtDescricaoKeyPress;
end;

procedure TfrmConsultaProdutos.btnPesquisarClick(Sender: TObject);
begin
  ExecutarPesquisa;
end;

procedure TfrmConsultaProdutos.btnLimparClick(Sender: TObject);
begin
  LimparPesquisa;
end;

procedure TfrmConsultaProdutos.btnAtualizarClick(Sender: TObject);
begin
  CarregarTodosProdutos;
end;

procedure TfrmConsultaProdutos.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmConsultaProdutos.LimparPesquisa;
begin
  edtCodigo.Clear;
  edtDescricao.Clear;
  CarregarTodosProdutos;
  FocarPrimeiroCampo;
end;

procedure TfrmConsultaProdutos.ExecutarPesquisa;
var
  ResultadoPesquisa: TObjectList<TProduto>;
begin
  if not ValidarCamposPesquisa then
    Exit;
    
  try
    Screen.Cursor := crHourGlass;
    
    // Liberar lista anterior se existir
    if Assigned(FProdutos) then
      FreeAndNil(FProdutos);
    
    // Executar pesquisa
    ResultadoPesquisa := FController.PesquisarProdutos(edtCodigo.Text, edtDescricao.Text);
    
    if Assigned(ResultadoPesquisa) then
    begin
      FProdutos := ResultadoPesquisa;
      PopularGridComProdutos(FProdutos);
      AtualizarContadorRegistros;
    end;
    
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TfrmConsultaProdutos.CarregarTodosProdutos;
var
  TodosProdutos: TObjectList<TProduto>;
begin
  try
    Screen.Cursor := crHourGlass;
    
    // Liberar lista anterior se existir
    if Assigned(FProdutos) then
      FreeAndNil(FProdutos);
    
    // Carregar todos os produtos
    TodosProdutos := FController.CarregarTodosProdutos;
    
    if Assigned(TodosProdutos) then
    begin
      FProdutos := TodosProdutos;
      PopularGridComProdutos(FProdutos);
      AtualizarContadorRegistros;
    end;
    
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TfrmConsultaProdutos.PopularGridComProdutos(AProdutos: TObjectList<TProduto>);
var
  I: Integer;
  Produto: TProduto;
begin
  if not Assigned(dmDados) or not Assigned(AProdutos) then
    Exit;
    
  try
    // Limpar dados anteriores
    dmDados.mtProdutos.EmptyDataSet;
    
    // Popular com novos dados
    for I := 0 to AProdutos.Count - 1 do
    begin
      Produto := AProdutos[I];
      if Assigned(Produto) then
      begin
        dmDados.mtProdutos.Append;
        dmDados.mtProdutos.FieldByName('codigo').AsInteger       := Produto.Codigo;
        dmDados.mtProdutos.FieldByName('descricao').AsString     := Produto.Descricao;
        dmDados.mtProdutos.FieldByName('preco_venda').AsCurrency := Produto.PrecoVenda;
        dmDados.mtProdutos.Post;
      end;
    end;
    
    // Posicionar no primeiro registro
    dmDados.mtProdutos.First;
    
  except
    on E: Exception do
      ShowMessage('Erro ao popular grid: ' + E.Message);
  end;
end;

procedure TfrmConsultaProdutos.AtualizarContadorRegistros;
var
  Total: Integer;
begin
  Total := 0;
  
  if Assigned(FProdutos) then
    Total := FProdutos.Count;
    
  if Total = 1 then
    lblTotal.Caption := '1 produto encontrado'
  else
    lblTotal.Caption := Format('%d produtos encontrados', [Total]);
end;

procedure TfrmConsultaProdutos.ExibirDetalhesProduto;
var
  Codigo: Integer;
  Produto: TProduto;
  DetalhesFormatados: string;
begin
  if not Assigned(dmDados) or dmDados.mtProdutos.IsEmpty then
    Exit;
    
  try
    Codigo := dmDados.mtProdutos.FieldByName('codigo').AsInteger;
    
    Produto := FController.BuscarProdutoPorCodigo(Codigo);
    
    if Assigned(Produto) then
    begin
      try
        DetalhesFormatados := FController.FormatarProdutoParaExibicao(Produto);
        ShowMessage(DetalhesFormatados);
      finally
        Produto.Free;
      end;
    end;
    
  except
    on E: Exception do
      ShowMessage('Erro ao exibir detalhes: ' + E.Message);
  end;
end;

function TfrmConsultaProdutos.ValidarCamposPesquisa: Boolean;
var
  CodigoTexto, DescricaoTexto: string;
begin
  Result := False;
  
  CodigoTexto := Trim(edtCodigo.Text);
  DescricaoTexto := Trim(edtDescricao.Text);
  
  // Verificar se pelo menos um campo foi preenchido
  if (CodigoTexto = '') and (DescricaoTexto = '') then
  begin
    ShowMessage('Informe pelo menos um critério de pesquisa (Código ou Descrição)');
    FocarPrimeiroCampo;
    Exit;
  end;
  
  // Validar código se informado
  if (CodigoTexto <> '') and (StrToIntDef(CodigoTexto, 0) <= 0) then
  begin
    ShowMessage('Código deve ser um número válido maior que zero');
    edtCodigo.SetFocus;
    edtCodigo.SelectAll;
    Exit;
  end;
  
  Result := True;
end;

procedure TfrmConsultaProdutos.FocarPrimeiroCampo;
begin
  if edtCodigo.CanFocus then
  begin
    edtCodigo.SetFocus;
    edtCodigo.SelectAll;
  end;
end;

procedure TfrmConsultaProdutos.edtCodigoKeyPress(Sender: TObject; var Key: Char);
begin
  // Permitir apenas números
  if not (Key in ['0'..'9', #8, #13]) then
    Key := #0;
    
  // Enter executa pesquisa
  if Key = #13 then
  begin
    Key := #0;
    ExecutarPesquisa;
  end;
end;

procedure TfrmConsultaProdutos.edtDescricaoKeyPress(Sender: TObject; var Key: Char);
begin
  // Enter executa pesquisa
  if Key = #13 then
  begin
    Key := #0;
    ExecutarPesquisa;
  end;
end;

procedure TfrmConsultaProdutos.dbgProdutosDblClick(Sender: TObject);
begin
  ExibirDetalhesProduto;
end;

end.