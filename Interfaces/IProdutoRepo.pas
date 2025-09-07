unit IProdutoRepo;

interface

uses
  System.Generics.Collections,
  Produto;

type
  IProdutoRepository = interface
    ['{D1E2F3A4-6B5C-7D8E-9F0A-3B4C5D6E7F8A}']
    function BuscarTodos: TObjectList<TProduto>;
    function BuscarPorCodigo(const ACodigo: Integer): TProduto;
    function BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
    function BuscarComFiltros(const ACodigo: string; const ADescricao: string): TObjectList<TProduto>;
    function Inserir(const AProduto: TProduto): Boolean;
    function Atualizar(const AProduto: TProduto): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function Existe(const ACodigo: Integer): Boolean;
  end;

implementation

end.