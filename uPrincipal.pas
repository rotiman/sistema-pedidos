unit uPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls,
  uDataModule, uConsultaClientes, uConsultaProdutos, uPedidos, DependencyManager, ExceptionHandler;

type
  TfrmPrincipal = class(TForm)
    MainMenu: TMainMenu;
    mnuCadastros: TMenuItem;
    mnuClientes: TMenuItem;
    mnuProdutos: TMenuItem;
    mnuMovimentacao: TMenuItem;
    mnuPedidos: TMenuItem;
    StatusBar: TStatusBar;
    pnlPrincipal: TPanel;
    mnuSair: TMenuItem;
    procedure mnuClientesClick(Sender: TObject);
    procedure mnuProdutosClick(Sender: TObject);
    procedure mnuPedidosClick(Sender: TObject);
    procedure mnuSairClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
    FDependencyManager: TDependencyManager;
    procedure InicializarFormulario;
    procedure ConfigurarInterface;
    procedure AtualizarStatusBar;
    procedure ExibirMensagemErro(const AMensagem: string);
    function ValidarConexaoBanco: Boolean;
  public
    { Public declarations }
    property DependencyManager: TDependencyManager read FDependencyManager;
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

// Units já incluídas na seção interface

{$R *.dfm}

procedure TfrmPrincipal.FormCreate(Sender: TObject);
begin
  try
    InicializarFormulario;
  except
    on E: Exception do
      TExceptionHandler.Instance.HandleExceptionWithType(E, etCritical, 'FormCreate');
  end;
end;

procedure TfrmPrincipal.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  try
    if Assigned(dmDados) then
    begin
      dmDados.Free;
      dmDados := nil;
    end;
    
    if Assigned(FDependencyManager) then
    begin
      FDependencyManager.Free;
      FDependencyManager := nil;
    end;
  except
    on E: Exception do
      TExceptionHandler.Instance.HandleException(E, 'FormClose');
  end;
end;

procedure TfrmPrincipal.mnuClientesClick(Sender: TObject);
var
  frmConsulta: TfrmConsultaClientes;
begin
  try
    if not ValidarConexaoBanco then
      Exit;
    
    frmConsulta := TfrmConsultaClientes.Create(Self);
    try
      frmConsulta.ShowModal;
    finally
      frmConsulta.Free;
    end;
    
  except
    on E: Exception do
      TExceptionHandler.Instance.HandleException(E, 'mnuClientesClick');
  end;
end;

procedure TfrmPrincipal.mnuProdutosClick(Sender: TObject);
var
  frmConsulta: TfrmConsultaProdutos;
begin
  try
    if not ValidarConexaoBanco then
      Exit;
    
    frmConsulta := TfrmConsultaProdutos.Create(Self);
    try
      frmConsulta.ShowModal;
    finally
      frmConsulta.Free;
    end;
    
  except
    on E: Exception do
      TExceptionHandler.Instance.HandleException(E, 'mnuProdutosClick');
  end;
end;

procedure TfrmPrincipal.mnuSairClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmPrincipal.InicializarFormulario;
begin
  // Criar o DataModule se não existir
  if not Assigned(dmDados) then
    dmDados := TdmDados.Create(Self);
  
  // Inicializar o gerenciador de dependências
  FDependencyManager := TDependencyManager.GetInstance;
  
  ConfigurarInterface;
  AtualizarStatusBar;
end;

procedure TfrmPrincipal.ConfigurarInterface;
begin
  // Configurações da interface podem ser adicionadas aqui
  Caption := 'Sistema de Pedidos';
  WindowState := wsMaximized;
end;

procedure TfrmPrincipal.AtualizarStatusBar;
const
  SISTEMA_VERSAO = 'Sistema de Pedidos';
  USUARIO_PADRAO = 'Administrador';
begin
  try
    StatusBar.Panels[0].Text := SISTEMA_VERSAO;
    StatusBar.Panels[1].Text := 'Data: ' + DateToStr(Now);
    StatusBar.Panels[2].Text := 'Usuário: ' + USUARIO_PADRAO;
    
    if ValidarConexaoBanco then
      StatusBar.Panels[3].Text := 'Banco: Conectado'
    else
      StatusBar.Panels[3].Text := 'Banco: Desconectado';
  except
    on E: Exception do
      StatusBar.Panels[0].Text := 'Erro ao atualizar status: ' + E.Message;
  end;
end;

procedure TfrmPrincipal.ExibirMensagemErro(const AMensagem: string);
begin
  TExceptionHandler.Instance.ShowError(AMensagem, 'FormPrincipal');
end;

function TfrmPrincipal.ValidarConexaoBanco: Boolean;
begin
  Result := False;
  
  try
    TExceptionHandler.Instance.ValidateAndRaise(Assigned(dmDados), 
      'DataModule não foi inicializado!', EConnectionException);
    
    TExceptionHandler.Instance.ValidateAndRaise(dmDados.FDConnection.Connected, 
      'Não foi possível conectar ao banco de dados!', EConnectionException);
    
    Result := True;
    
  except
    on E: EConnectionException do
    begin
      TExceptionHandler.Instance.HandleException(E, 'ValidarConexaoBanco');
      Result := False;
    end;
  end;
end;

procedure TfrmPrincipal.FormShow(Sender: TObject);
begin
  AtualizarStatusBar;
end;

procedure TfrmPrincipal.mnuPedidosClick(Sender: TObject);
begin
  try
    if not ValidarConexaoBanco then
      Exit;
      
    if not Assigned(frmPedidos) then
      frmPedidos := TfrmPedidos.Create(Self);
      
    frmPedidos.ShowModal;
  except
    on E: Exception do
      TExceptionHandler.Instance.HandleException(E, 'mnuPedidosClick');
  end;
end;

end.