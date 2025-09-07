unit uPedidos;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.DBGrids, Vcl.Grids, Data.DB, Datasnap.DBClient, System.Generics.Collections,
  PedidoController, Pedido, DependencyManager;

type
  TfrmPedidos = class(TForm)
    pnlTop: TPanel;
    pnlClient: TPanel;
    pnlBottom: TPanel;
    lblCodigoCliente: TLabel;
    edtCodigoCliente: TEdit;
    lblNomeCliente: TLabel;
    edtNomeCliente: TEdit;
    lblNumeroPedido: TLabel;
    edtNumeroPedido: TEdit;
    lblDataEmissao: TLabel;
    edtDataEmissao: TEdit;
    pnlItens: TPanel;
    lblCodigoProduto: TLabel;
    edtCodigoProduto: TEdit;
    lblDescricaoProduto: TLabel;
    edtDescricaoProduto: TEdit;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblValorUnitario: TLabel;
    edtValorUnitario: TEdit;
    btnInserirItem: TButton;
    grdItens: TDBGrid;
    dsItens: TDataSource;
    mtItens: TClientDataSet;
    mtItenscodigo_produto: TIntegerField;
    mtItensdescricao_produto: TStringField;
    mtItensquantidade: TCurrencyField;
    mtItensvalor_unitario: TCurrencyField;
    mtItensvalor_total: TCurrencyField;
    pnlRodape: TPanel;
    lblTotalPedido: TLabel;
    lblValorTotal: TLabel;
    btnGravarPedido: TButton;
    btnCarregarPedido: TButton;
    btnCancelarPedido: TButton;
    btnNovoPedido: TButton;
    btnLimpar: TButton;
    
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure edtCodigoClienteExit(Sender: TObject);
    procedure edtCodigoProdutoExit(Sender: TObject);
    procedure btnInserirItemClick(Sender: TObject);
    procedure btnGravarPedidoClick(Sender: TObject);
    procedure btnCarregarPedidoClick(Sender: TObject);
    procedure btnCancelarPedidoClick(Sender: TObject);
    procedure btnNovoPedidoClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure grdItensKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure grdItensDblClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    
  private
    FController: TPedidoController;
    FModoEdicao: Boolean;
    FItemEditando: TPedidoItem;
    
    procedure ConfigurarComponentes;
    procedure ConfigurarGrid;
    procedure ConfigurarMemTable;
    procedure LimparCampos;
    procedure LimparCamposItem;
    procedure AtualizarGrid;
    procedure AtualizarTotais;
    procedure AtualizarBotoes;
    procedure CarregarDadosPedido;
    procedure CarregarItensGrid;
    procedure ValidarCamposItem;
    function ObterValorCurrency(const ATexto: string): Currency;
    procedure FocarProximoCampo(ACampoAtual: TWinControl);
    
    // Eventos do Controller
    procedure OnAtualizarView;
    procedure OnNotificarErro(const AMensagem: string);
    procedure OnNotificarSucesso(const AMensagem: string);
    
  public
    { Public declarations }
  end;

var
  frmPedidos: TfrmPedidos;

implementation

{$R *.dfm}

uses
  System.Math, Vcl.Mask;

procedure TfrmPedidos.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  btnLimparClick(Self);
end;

Procedure TfrmPedidos.FormCreate(Sender: TObject);
begin
  FController := TDependencyManager.GetInstance.GetPedidoController;
  
  // Configurar eventos do controller
  FController.OnAtualizarView := OnAtualizarView;
  FController.OnNotificarErro := OnNotificarErro;
  FController.OnNotificarSucesso := OnNotificarSucesso;
  
  FModoEdicao := False;
  FItemEditando := nil;
  
  ConfigurarComponentes;
  ConfigurarMemTable;
  ConfigurarGrid;
  LimparCampos;
end;

procedure TfrmPedidos.FormDestroy(Sender: TObject);
begin
  // O controller é gerenciado pelo DependencyManager
  FController := nil;
end;

procedure TfrmPedidos.FormShow(Sender: TObject);
begin
  edtCodigoCliente.SetFocus;
end;

procedure TfrmPedidos.ConfigurarComponentes;
begin
  // Configurar campos como somente leitura
  edtNomeCliente.ReadOnly      := True;
  edtNumeroPedido.ReadOnly     := True;
  edtDataEmissao.ReadOnly      := True;
  edtDescricaoProduto.ReadOnly := True;
  
  // Configurar cores
  edtNomeCliente.Color      := clBtnFace;
  edtNumeroPedido.Color     := clBtnFace;
  edtDataEmissao.Color      := clBtnFace;
  edtDescricaoProduto.Color := clBtnFace;
  
  // Configurar alinhamento dos campos numéricos
  edtQuantidade.Alignment    := taRightJustify;
  edtValorUnitario.Alignment := taRightJustify;
end;

procedure TfrmPedidos.ConfigurarMemTable;
begin
  if not mtItens.Active then
  begin
    mtItens.CreateDataSet;
    mtItens.Open;
  end;
end;

procedure TfrmPedidos.ConfigurarGrid;
begin
  // Configurar larguras das colunas
  grdItens.Columns[0].Width := 80;  // Código
  grdItens.Columns[1].Width := 200; // Descrição
  grdItens.Columns[2].Width := 80;  // Quantidade
  grdItens.Columns[3].Width := 100; // Valor Unitário
  grdItens.Columns[4].Width := 100; // Valor Total
  
  // Configurar títulos
  grdItens.Columns[0].Title.Caption := 'Código';
  grdItens.Columns[1].Title.Caption := 'Descrição';
  grdItens.Columns[2].Title.Caption := 'Quantidade';
  grdItens.Columns[3].Title.Caption := 'Vlr. Unitário';
  grdItens.Columns[4].Title.Caption := 'Vlr. Total';
  
  // Configurar alinhamento
  grdItens.Columns[0].Alignment := taCenter;
  grdItens.Columns[2].Alignment := taRightJustify;
  grdItens.Columns[3].Alignment := taRightJustify;
  grdItens.Columns[4].Alignment := taRightJustify;
  
  // Configurar opções
  grdItens.Options := grdItens.Options + [dgRowSelect, dgAlwaysShowSelection];
end;

procedure TfrmPedidos.LimparCampos;
begin
  edtCodigoCliente.Clear;
  edtNomeCliente.Clear;
  edtNumeroPedido.Clear;
  edtDataEmissao.Clear;
  LimparCamposItem;
  
  mtItens.EmptyDataSet;
  lblValorTotal.Caption := 'R$ 0,00';
  
  AtualizarBotoes;
end;

procedure TfrmPedidos.LimparCamposItem;
begin
  edtCodigoProduto.Clear;
  edtDescricaoProduto.Clear;
  edtQuantidade.Clear;
  edtValorUnitario.Clear;
  
  FModoEdicao   := False;
  FItemEditando := nil;
  btnInserirItem.Caption := 'Inserir Item';
end;

procedure TfrmPedidos.AtualizarGrid;
begin
  CarregarItensGrid;
  AtualizarTotais;
end;

procedure TfrmPedidos.AtualizarTotais;
var
  Total: Currency;
begin
  Total := FController.ObterTotalPedido;
  lblValorTotal.Caption := FormatCurr('R$ #,##0.00', Total);
end;

procedure TfrmPedidos.AtualizarBotoes;
var
  TemPedido: Boolean;
  ClienteInformado: Boolean;
begin
  TemPedido := Assigned(FController.PedidoAtual);
  ClienteInformado := Trim(edtCodigoCliente.Text) <> '';
  
  btnGravarPedido.Enabled   := TemPedido and FController.PedidoPossuiItens;
  btnCarregarPedido.Visible := not ClienteInformado;
  btnCancelarPedido.Visible := not ClienteInformado;
  btnNovoPedido.Enabled     := ClienteInformado;
  
  // Campos de item
  edtCodigoProduto.Enabled := TemPedido;
  edtQuantidade.Enabled    := TemPedido;
  edtValorUnitario.Enabled := TemPedido;
  btnInserirItem.Enabled   := TemPedido;
end;

procedure TfrmPedidos.CarregarDadosPedido;
begin
  if Assigned(FController.PedidoAtual) then
  begin
    edtNumeroPedido.Text  := IntToStr(FController.PedidoAtual.NumeroPedido);
    edtDataEmissao.Text   := DateToStr(FController.PedidoAtual.DataEmissao);
    edtCodigoCliente.Text := IntToStr(FController.PedidoAtual.CodigoCliente);
    edtNomeCliente.Text   := FController.PedidoAtual.NomeCliente;
  end;
end;

procedure TfrmPedidos.CarregarItensGrid;
var
  I: Integer;
  Item: TPedidoItem;
begin
  mtItens.EmptyDataSet;
  
  if Assigned(FController.ItensAtual) then
  begin
    for I := 0 to FController.ItensAtual.Count - 1 do
    begin
      Item := FController.ItensAtual[I];
      if Assigned(Item) then
      begin
        mtItens.Append;
        mtItenscodigo_produto.AsInteger   := Item.CodigoProduto;
        mtItensdescricao_produto.AsString := Item.DescricaoProduto;
        mtItensquantidade.AsCurrency      := Item.Quantidade;
        mtItensvalor_unitario.AsCurrency  := Item.ValorUnitario;
        mtItensvalor_total.AsCurrency     := Item.ValorTotal;
        mtItens.Post;
      end;
    end;
  end;
end;

function TfrmPedidos.ObterValorCurrency(const ATexto: string): Currency;
var
  Texto: string;
begin
  Result := 0;
  Texto := StringReplace(ATexto, '.', '', [rfReplaceAll]);
  Texto := StringReplace(Texto, ',', FormatSettings.DecimalSeparator, []);
  
  if Texto <> '' then
    Result := StrToCurrDef(Texto, 0);
end;

procedure TfrmPedidos.FocarProximoCampo(ACampoAtual: TWinControl);
begin
  if ACampoAtual = edtCodigoProduto then
    edtQuantidade.SetFocus
  else if ACampoAtual = edtQuantidade then
    edtValorUnitario.SetFocus
  else if ACampoAtual = edtValorUnitario then
    btnInserirItem.SetFocus;
end;

procedure TfrmPedidos.ValidarCamposItem;
begin
  if Trim(edtCodigoProduto.Text) = '' then
  begin
    ShowMessage('Código do produto deve ser informado');
    edtCodigoProduto.SetFocus;
    Abort;
  end;
  
  if Trim(edtQuantidade.Text) = '' then
  begin
    ShowMessage('Quantidade deve ser informada');
    edtQuantidade.SetFocus;
    Abort;
  end;
  
  if Trim(edtValorUnitario.Text) = '' then
  begin
    ShowMessage('Valor unitário deve ser informado');
    edtValorUnitario.SetFocus;
    Abort;
  end;
end;

procedure TfrmPedidos.edtCodigoClienteExit(Sender: TObject);
var
  CodigoCliente: Integer;
  NomeCliente: string;
begin
  if Trim(edtCodigoCliente.Text) = '' then
  begin
    edtNomeCliente.Clear;
    AtualizarBotoes;
    Exit;
  end;
  
  CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
  if CodigoCliente <= 0 then
  begin
    ShowMessage('Código do cliente inválido');
    edtCodigoCliente.SetFocus;
    Exit;
  end;
  
  if FController.ValidarCodigoCliente(CodigoCliente) then
  begin
    NomeCliente := FController.ObterNomeCliente(CodigoCliente);
    edtNomeCliente.Text := NomeCliente;
  end
  else
  begin
    ShowMessage('Cliente não encontrado');
    edtCodigoCliente.SetFocus;
    Exit;
  end;
  
  AtualizarBotoes;
end;

procedure TfrmPedidos.edtCodigoProdutoExit(Sender: TObject);
var
  CodigoProduto: Integer;
  DescricaoProduto: string;
begin
  if Trim(edtCodigoProduto.Text) = '' then
  begin
    edtDescricaoProduto.Clear;
    Exit;
  end;
  
  CodigoProduto := StrToIntDef(edtCodigoProduto.Text, 0);
  if CodigoProduto <= 0 then
  begin
    ShowMessage('Código do produto inválido');
    edtCodigoProduto.SetFocus;
    Exit;
  end;
  
  if FController.ValidarCodigoProduto(CodigoProduto) then
  begin
    DescricaoProduto         := FController.ObterDescricaoProduto(CodigoProduto);
    edtDescricaoProduto.Text := DescricaoProduto;
    FocarProximoCampo(edtCodigoProduto);
  end
  else
  begin
    ShowMessage('Produto não encontrado');
    edtCodigoProduto.SetFocus;
  end;
end;

procedure TfrmPedidos.btnInserirItemClick(Sender: TObject);
var
  CodigoProduto: Integer;
  Quantidade, ValorUnitario: Currency;
begin
  try
    ValidarCamposItem;
    
    CodigoProduto := StrToInt(edtCodigoProduto.Text);
    Quantidade    := ObterValorCurrency(edtQuantidade.Text);
    ValorUnitario := ObterValorCurrency(edtValorUnitario.Text);
    
    if FModoEdicao and Assigned(FItemEditando) then
    begin
      // Editar item existente
      if FController.EditarItem(FItemEditando, Quantidade, ValorUnitario) then
      begin
        AtualizarGrid;
        LimparCamposItem;
        edtCodigoProduto.SetFocus;
      end;
    end
    else
    begin
      // Adicionar novo item
      if FController.AdicionarItem(CodigoProduto, Quantidade, ValorUnitario) then
      begin
        AtualizarGrid;
        LimparCamposItem;
        edtCodigoProduto.SetFocus;
      end;
    end;
    
  except
    on E: Exception do
      ShowMessage('Erro ao processar item: ' + E.Message);
  end;
end;

procedure TfrmPedidos.btnGravarPedidoClick(Sender: TObject);
begin
  if FController.GravarPedido then
  begin
    LimparCampos;
    edtCodigoCliente.SetFocus;
  end;
end;

procedure TfrmPedidos.btnCarregarPedidoClick(Sender: TObject);
var
  NumeroPedido: string;
  Numero: Integer;
begin
  NumeroPedido := InputBox('Carregar Pedido', 'Informe o número do pedido:', '');
  if Trim(NumeroPedido) = '' then
    Exit;
    
  Numero := StrToIntDef(NumeroPedido, 0);
  if Numero <= 0 then
  begin
    ShowMessage('Número do pedido inválido');
    Exit;
  end;
  
  if FController.CarregarPedido(Numero) then
  begin
    CarregarDadosPedido;
    AtualizarGrid;
    AtualizarBotoes;
  end;
end;

procedure TfrmPedidos.btnCancelarPedidoClick(Sender: TObject);
var
  NumeroPedido: string;
  Numero: Integer;
begin
  NumeroPedido := InputBox('Cancelar Pedido', 'Informe o número do pedido:', '');
  if Trim(NumeroPedido) = '' then
    Exit;
    
  Numero := StrToIntDef(NumeroPedido, 0);
  if Numero <= 0 then
  begin
    ShowMessage('Número do pedido inválido');
    Exit;
  end;
  
  FController.CancelarPedido(Numero);
end;

procedure TfrmPedidos.btnNovoPedidoClick(Sender: TObject);
var
  CodigoCliente: Integer;
begin
  CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
  if CodigoCliente <= 0 then
  begin
    ShowMessage('Informe o código do cliente');
    edtCodigoCliente.SetFocus;
    Exit;
  end;
  
  if FController.IniciarNovoPedido(CodigoCliente) then
  begin
    CarregarDadosPedido;
    AtualizarBotoes;
    edtCodigoProduto.SetFocus;
  end;
end;

procedure TfrmPedidos.btnLimparClick(Sender: TObject);
begin
  FController.LimparPedidoAtual;
  LimparCampos;
  edtCodigoCliente.SetFocus;
end;

procedure TfrmPedidos.grdItensKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Item: TPedidoItem;
  Indice: Integer;
begin
  if not mtItens.Active or mtItens.IsEmpty then
    Exit;
    
  Indice := mtItens.RecNo - 1;
  if (Indice < 0) or (Indice >= FController.ItensAtual.Count) then
    Exit;
    
  Item := FController.ItensAtual[Indice];
  if not Assigned(Item) then
    Exit;
    
  case Key of
    VK_RETURN:
    begin
      // Editar item
      FModoEdicao   := True;
      FItemEditando := Item;
      
      edtCodigoProduto.Text    := IntToStr(Item.CodigoProduto);
      edtDescricaoProduto.Text := Item.DescricaoProduto;
      edtQuantidade.Text       := CurrToStr(Item.Quantidade);
      edtValorUnitario.Text    := CurrToStr(Item.ValorUnitario);
      
      btnInserirItem.Caption := 'Atualizar Item';
      edtQuantidade.SetFocus;
    end;
    
    VK_DELETE:
    begin
      // Remover item
      if FController.RemoverItem(Item) then
        AtualizarGrid;
    end;
  end;
end;

procedure TfrmPedidos.grdItensDblClick(Sender: TObject);
begin
  // Simular ENTER
  var Key: Word := VK_RETURN;
  var Shift: TShiftState := [];
  grdItensKeyDown(Sender, Key, Shift);
end;

// Eventos do Controller
procedure TfrmPedidos.OnAtualizarView;
begin
  CarregarDadosPedido;
  AtualizarGrid;
  AtualizarBotoes;
end;

procedure TfrmPedidos.OnNotificarErro(const AMensagem: string);
begin
  ShowMessage('Erro: ' + AMensagem);
end;

procedure TfrmPedidos.OnNotificarSucesso(const AMensagem: string);
begin
  ShowMessage(AMensagem);
end;

end.