unit IClienteServ;

interface

uses
  System.Generics.Collections,
  Cliente;

type
  IClienteService = interface
    ['{C9A6B3D2-5E4F-7A8B-9C1D-2E3F4A5B6C7D}']
    function BuscarTodos: TObjectList<TCliente>;
    function BuscarPorCodigo(const ACodigo: Integer): TCliente;
    function BuscarPorNome(const ANome: string): TObjectList<TCliente>;
    function BuscarComFiltros(const ACodigo: string; const ANome: string): TObjectList<TCliente>;
    function Inserir(const ACliente: TCliente): Boolean;
    function Atualizar(const ACliente: TCliente): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
  end;

implementation

end.