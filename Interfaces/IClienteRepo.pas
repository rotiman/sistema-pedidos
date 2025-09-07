unit IClienteRepo;

interface

uses
  System.Generics.Collections,
  Cliente;

type
  IClienteRepository = interface
    ['{B8F5E2A1-4C3D-4E5F-8A9B-1C2D3E4F5A6B}']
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

end.