# Sistema de Pedidos

Um sistema completo de gerenciamento de pedidos desenvolvido em Delphi com arquitetura em camadas, utilizando padrões de design como Repository, Service e Dependency Injection.

## 🚀 Funcionalidades

### Gestão de Clientes
- ✅ Cadastro, consulta, edição e exclusão de clientes
- ✅ Validação de dados (nome, cidade obrigatórios)
- ✅ Interface de consulta com filtros

### Gestão de Produtos
- ✅ Cadastro, consulta, edição e exclusão de produtos
- ✅ Controle de preços
- ✅ Validação de dados (descrição e preço obrigatórios)

### Gestão de Pedidos
- ✅ Criação de pedidos com múltiplos itens
- ✅ Cálculo automático de valores
- ✅ Operações CRUD completas (Create, Read, Update, Delete)
- ✅ Transações de banco de dados para integridade
- ✅ Validação de regras de negócio

## 🛠️ Tecnologias Utilizadas

- **Linguagem**: Object Pascal (Delphi)
- **IDE**: Embarcadero Delphi
- **Banco de Dados**: MySQL
- **Componentes**: FireDAC para acesso a dados
- **Arquitetura**: Clean Architecture com camadas bem definidas

## 📁 Estrutura do Projeto

```
SistemaPedidos/
├── Controllers/           # Controladores da aplicação
│   ├── ClienteController.pas
│   ├── PedidoController.pas
│   └── ProdutoController.pas
├── Core/                  # Núcleo da aplicação
│   ├── DependencyManager.pas
│   └── ExceptionHandler.pas
├── DataBase/                  # Script do banco
│   ├── pedidos_venda.sql
├── Interfaces/            # Contratos e interfaces
│   ├── IClienteRepo.pas
│   ├── IClienteServ.pas
│   ├── IPedidoRepo.pas
│   ├── IPedidoServ.pas
│   ├── IProdutoRepo.pas
│   └── IProdutoServ.pas
├── Models/                # Modelos de domínio
│   ├── Cliente.pas
│   ├── Pedido.pas
│   └── Produto.pas
├── Repositories/          # Camada de acesso a dados
│   ├── ClienteRepository.pas
│   ├── PedidoRepository.pas
│   └── ProdutoRepository.pas
├── Services/              # Lógica de negócio
│   ├── ClienteService.pas
│   ├── PedidoService.pas
│   └── ProdutoService.pas
├── config/                # Configurações
│   ├── database.ini
│   └── FDDrivers.ini
└── Forms/                 # Interface do usuário
    ├── uPrincipal.pas
    ├── uConsultaClientes.pas
    ├── uConsultaProdutos.pas
    └── uPedidos.pas
```

## 🗄️ Estrutura do Banco de Dados

### Tabela: clientes
```sql
CREATE TABLE clientes (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cidade VARCHAR(50) NOT NULL,
    uf CHAR(2)
);
```

### Tabela: produtos
```sql
CREATE TABLE produtos (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(100) NOT NULL,
    preco_venda DECIMAL(10,2) NOT NULL
);
```

### Tabela: pedidos
```sql
CREATE TABLE pedidos (
    numero_pedido INT AUTO_INCREMENT PRIMARY KEY,
    data_emissao DATE NOT NULL,
    codigo_cliente INT NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (codigo_cliente) REFERENCES clientes(codigo)
);
```

### Tabela: pedidos_produtos
```sql
CREATE TABLE pedidos_produtos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_pedido INT NOT NULL,
    codigo_produto INT NOT NULL,
    quantidade INT NOT NULL,
    valor_unitario DECIMAL(10,2) NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (numero_pedido) REFERENCES pedidos(numero_pedido),
    FOREIGN KEY (codigo_produto) REFERENCES produtos(codigo)
);
```

## ⚙️ Configuração e Instalação

### Pré-requisitos
- Embarcadero Delphi (versão 10.3 ou superior)
- MySQL Server
- Componentes FireDAC

### Configuração do Banco de Dados

1. **Instale o MySQL** e crie um banco de dados:
```sql
CREATE DATABASE pedidos_venda;
```

2. **Execute os scripts SQL** para criar as tabelas (veja estrutura acima)

3. **Configure a conexão** no arquivo `config/database.ini`:
```ini
[DATABASE]
DriverID=MySQL
Server=localhost
Port=3306
Database=pedidos_venda
User_Name=seu_usuario
Password=sua_senha
```

### Compilação e Execução

1. **Clone o repositório**:
```bash
git clone https://github.com/rotiman/sistema-pedidos.git
cd sistema-pedidos
```

2. **Abra o projeto** no Delphi:
   - Abra o arquivo `SistemaPedidos.dproj`

3. **Compile o projeto**:
```bash
dcc32 SistemaPedidos.dpr
```

4. **Execute a aplicação**:
```bash
./SistemaPedidos.exe
```

## 🏗️ Arquitetura

O projeto segue os princípios da **Clean Architecture** com separação clara de responsabilidades:

### Camadas

1. **Models**: Entidades de domínio com validações
2. **Interfaces**: Contratos que definem comportamentos
3. **Repositories**: Acesso e persistência de dados
4. **Services**: Lógica de negócio e regras
5. **Controllers**: Coordenação entre UI e Services
6. **Core**: Utilitários e gerenciamento de dependências

### Padrões Utilizados

- **Repository Pattern**: Abstração do acesso a dados
- **Service Layer**: Encapsulamento da lógica de negócio
- **Dependency Injection**: Inversão de controle
- **Exception Handling**: Tratamento centralizado de erros

## 📋 Como Usar

### Gestão de Clientes
1. Acesse o menu "Cadastros" → "Clientes"
2. Use os botões para Incluir, Alterar ou Excluir
3. Preencha os campos obrigatórios (Nome e Cidade)

### Gestão de Produtos
1. Acesse o menu "Cadastros" → "Produtos"
2. Cadastre produtos com descrição e preço
3. Use a consulta para localizar produtos

### Criação de Pedidos
1. Acesse o menu "Vendas" → "Pedidos"
2. Selecione um cliente
3. Adicione produtos ao pedido
4. O sistema calcula automaticamente os totais
5. Grave o pedido

## 🧪 Testes

Para testar a aplicação:

1. **Compile o projeto**:
```bash
dcc32 SistemaPedidos.dpr
```

2. **Execute os testes**:
```bash
./SistemaPedidos.exe
```

3. **Verifique os logs** em `sistema_log.txt` para debugging

## 🤝 Contribuição

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📝 Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## 📞 Contato

Moisés Rotiman - moises.rotiman@gmail.com

Link do Projeto: [https://github.com/rotiman/sistema-pedidos](https://github.com/rotiman/sistema-pedidos)

## 🙏 Agradecimentos

- Embarcadero Technologies pelo Delphi
- Comunidade Delphi Brasil
- Contribuidores do projeto FireDAC

---

**Desenvolvido com ❤️ em Delphi**