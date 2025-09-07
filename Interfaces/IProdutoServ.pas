unit IProdutoServ;

interface

uses
  System.Generics.Collections,
  Produto;

type
  IProdutoService = interface
    ['{E2F3A4B5-7C6D-8E9F-0A1B-4C5D6E7F8A9B}']
    function BuscarTodos: TObjectList<TProduto>;
    function BuscarPorCodigo(const ACodigo: Integer): TProduto;
    function BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
    function BuscarComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
    function Inserir(const AProduto: TProduto): Boolean;
    function Atualizar(const AProduto: TProduto): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function ProdutoExiste(const ACodigo: Integer): Boolean;
  end;

implementation

end.