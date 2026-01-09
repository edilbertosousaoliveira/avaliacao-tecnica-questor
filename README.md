# Avaliação Técnica (Delphi) – Sorteio de Carro

## Objetivo

Este projeto foi desenvolvido como parte do processo de avaliação técnica para a vaga de **Desenvolvedor Delphi** na **Questor**.

O objetivo é demonstrar:
- Domínio da linguagem **Delphi**
- Aplicação de **Programação Orientada a Objetos**
- Uso dos **princípios SOLID**
- Organização e legibilidade de código (Clean Code)
- Conhecimento em **SQL** e manipulação de dados

---

## Contexto do Problema

A empresa **Taif** lançou o carro *Marea*, que apresentou diversos problemas após a venda.
Como forma de compensação, a empresa decidiu realizar um **sorteio** oferecendo um **crédito de R$ 50,00**
para a compra de um novo veículo.

### Regras do Sorteio

- Apenas os **15 primeiros clientes**, considerando a **data da venda**
- Apenas clientes cujo **CPF inicia com o dígito 0**
- Apenas clientes que compraram carros com **ano de lançamento 2021**
- Clientes que compraram **mais de um carro do modelo Marea** são desclassificados

---

## Arquitetura da Aplicação

A aplicação foi estruturada em **camadas bem definidas**, visando desacoplamento,
manutenibilidade e facilidade de evolução.

### Camadas

- **View** - Interface gráfica e interação com o usuário

- **Service** - Implementação das regras de negócio

- **Repository** - Acesso e persistência de dados

- **Entity** - Representação das tabelas do banco de dados

- **DTO** - Objetos para transporte de dados entre camadas

- **Connection** - Abstração da conexão com banco de dados

- **Persistence** - Mapeamento objeto-relacional baseado em RTTI + Attributes

- **Container** - Container próprio de Injeção de Dependência (DI)

- **Util / Exception** - Utilitários e tratamento centralizado de exceções

---

## Padrões de Projeto Utilizados

- **Repository Pattern**
- **Factory Pattern**
- **DTO (Data Transfer Object)**
- **Service Layer**
- **Dependency Injection (Container próprio)**
- **ORM (RTTI + Attributes)**
- **Abstração de infraestrutura (Database Provider)**

---

## Princípios SOLID

- **S (Single Responsibility)**  
  Cada classe possui uma única responsabilidade.

- **O (Open/Closed)**  
  O código está aberto para extensão e fechado para modificação.

- **L (Liskov Substitution)**  
  Implementações respeitam os contratos definidos por interfaces.

- **I (Interface Segregation)**  
  Interfaces pequenas e específicas.

- **D (Dependency Inversion)**  
  Dependência de abstrações, não de implementações concretas.

---

## ORM Próprio (RTTI + Attributes)

Foi implementado um **ORM próprio**, sem dependência de frameworks externos, utilizando:

- **RTTI** para inspeção de tipos em tempo de execução
- **Attributes** para mapeamento objeto-relacional

### Características

- Mapeamento de classes para tabelas
- Mapeamento de propriedades para colunas
- Geração automática de SQL
- Suporte a operações básicas de persistência
- Abstração completa do banco de dados

Essa abordagem permite:
- Redução de SQL repetitivo
- Maior legibilidade
- Facilidade de manutenção e evolução

---

## Container de Injeção de Dependência (DI)

O projeto implementa um **Container de Injeção de Dependência próprio**, responsável por:

- Registro de interfaces e implementações
- Resolução automática de dependências

### Benefícios

- Baixo acoplamento entre camadas
- Facilidade para testes
- Substituição simples de implementações
- Código mais limpo e organizado

---

## Multi-banco de Dados

A aplicação foi preparada para suportar múltiplos bancos de dados através da interface
`IDatabaseProvider`.

### Implementação atual
- PostgreSQL

### Possíveis extensões
- Firebird
- SQL Server
- Oracle

A escolha do banco é feita via **Factory**, sem impacto nas camadas superiores.

---

## Como Compilar o Projeto
### Pré-requisitos

- Delphi **XE8 ou superior**
- Nenhuma instalação de componentes é necessária

---

## Como Executar a Aplicação

### Localização do Executável

O executável da aplicação está disponível na pasta **app**

### Pré-requisitos

- Sistema operacional Windows
- Nenhuma instalação prévia de client de banco de dados é necessária

### Fluxo de Inicialização

Ao executar a aplicação pela primeira vez, o sistema realiza automaticamente os seguintes passos:

1. **Extração de Dependências**
   - As DLLs necessárias para conexão com o banco de dados (client nativo)
     são extraídas automaticamente a partir dos recursos embutidos na aplicação.

2. **Configuração do Banco de Dados**
   - Caso não exista um banco configurado, a aplicação abre automaticamente
     uma **janela de configuração de conexão**, onde o usuário informa:
     - Tipo do banco de dados
     - Host
     - Porta
     - Nome do banco
     - Usuário
     - Senha

3. **Criação Automática do Banco**
   - Caso o banco informado não exista, a aplicação realiza a **criação automática**
     do banco de dados.

4. **Execução de DDL**
   - Após a conexão ser estabelecida, o sistema executa automaticamente
     os scripts **DDL** extraídos automaticamente a partir dos recursos embutidos na aplicação, criando todas as tabelas necessárias para a aplicação.
   - A execução é incremental e controlada, evitando recriação desnecessária.

5. **Inicialização da Aplicação**
   - Com o ambiente configurado, a aplicação é carregada e fica pronta
     para uso.


---

## Funcionalidades Implementadas

- Inserção de:
  - Clientes da quantidade informada
  - Carros e modelos da quantidade informada
  - 5 vendas (uma por cliente, cada uma com um modelo diferente)
- Exclusão das vendas dos clientes **não sorteados**, sem uso do comando `IN`
- Cálculo de:
  - Quantidade de vendas do modelo de carro informado
  - Quantidade de vendas do modelo de carro informado por cliente
  - Quantidade de clientes sem vendas
  - Lista de clientes sorteados

---

## SQL e Performance

- Uso de `JOIN`, `GROUP BY`, `HAVING`
- Uso de `EXISTS` e `NOT EXISTS`
- Uso de `FUNCTION` e `PROCEDURE`
- Evitado o uso do comando `IN` conforme requisito
- Consultas escritas visando clareza e boa performance

---

## Tratamento de Erros

O projeto utiliza exceções semânticas para representar erros de negócio, como:

- Erros de persistência
- Inconsistências de dados

---

## Considerações Finais

Este projeto foi tratado como um **mini projeto de produção**, e não apenas como
um teste técnico, priorizando:

- Qualidade de código
- Organização
- Escalabilidade
- Clareza para manutenção futura

---

## Autor

**Edilberto de Sousa Oliveira**  

www.linkedin.com/in/edilberto-sousa-oliveira
