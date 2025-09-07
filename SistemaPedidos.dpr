program SistemaPedidos;

uses
  System.Classes,
  Vcl.Forms,
  Data.DB,
  Data.FMTBcd,
  FireDAC.Comp.DataSet,
  uConsultaClientes in 'uConsultaClientes.pas' {frmConsultaClientes},
  uConsultaProdutos in 'uConsultaProdutos.pas' {frmConsultaProdutos},
  uDataModule in 'uDataModule.pas' {dmDados: TDataModule},
  uPrincipal in 'uPrincipal.pas' {frmPrincipal},
  ClienteController in 'Controllers\ClienteController.pas',
  ProdutoController in 'Controllers\ProdutoController.pas',
  DependencyManager in 'Core\DependencyManager.pas',
  ExceptionHandler in 'Core\ExceptionHandler.pas',
  IClienteRepo in 'Interfaces\IClienteRepo.pas',
  IClienteServ in 'Interfaces\IClienteServ.pas',
  IProdutoRepo in 'Interfaces\IProdutoRepo.pas',
  IProdutoServ in 'Interfaces\IProdutoServ.pas',
  IPedidoRepo in 'Interfaces\IPedidoRepo.pas',
  IPedidoServ in 'Interfaces\IPedidoServ.pas',
  Cliente in 'Models\Cliente.pas',
  Produto in 'Models\Produto.pas',
  Pedido in 'Models\Pedido.pas',
  ClienteRepository in 'Repositories\ClienteRepository.pas',
  ProdutoRepository in 'Repositories\ProdutoRepository.pas',
  PedidoRepository in 'Repositories\PedidoRepository.pas',
  ClienteService in 'Services\ClienteService.pas',
  ProdutoService in 'Services\ProdutoService.pas',
  PedidoService in 'Services\PedidoService.pas',
  PedidoController in 'Controllers\PedidoController.pas',
  uPedidos in 'uPedidos.pas' {frmPedidos};

{$R *.res}

begin
  // Registrar classes de campo necessárias
  RegisterClass(TIntegerField);
  RegisterClass(TStringField);
  RegisterClass(TCurrencyField);
  
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TdmDados, dmDados);
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.CreateForm(TfrmConsultaClientes, frmConsultaClientes);
  Application.CreateForm(TfrmConsultaProdutos, frmConsultaProdutos);
  Application.CreateForm(TfrmPedidos, frmPedidos);
  Application.Run;
end.
