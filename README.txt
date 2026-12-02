============================================================
 PROJETO LERNARIO: UMA FERRAMENTA PESSOAL DE APRENDIZADO DE IDIOMAS
============================================================

Autor: Arthur (com assistência de IA)
Versão: 1.0 (Arquitetura do MVP)
Data: 2023-10-27

--------------------
1. VISÃO E OBJETIVOS
--------------------

Lernario é uma aplicação desktop de uso pessoal, inspirada em softwares como o LingQ, projetada para auxiliar no aprendizado de idiomas através do método de "comprehensible input". O foco principal é a leitura de textos longos (livros), permitindo que o usuário identifique, traduza e rastreie seu conhecimento de vocabulário de forma interativa e visual.

O projeto nasce da necessidade de uma ferramenta customizável, de código aberto e controlada pelo próprio usuário, permitindo a implementação de funcionalidades específicas e a evolução de acordo com as próprias demandas de aprendizado, sem depender de assinaturas ou plataformas de terceiros.

**Objetivos Principais:**

*   **O-1:** Criar um ambiente de leitura que forneça feedback visual instantâneo sobre o vocabulário conhecido e desconhecido do usuário.
*   **O-2:** Automatizar o processo de identificação da forma base (lema) de cada palavra em um texto, removendo a complexidade de flexões de gênero, número, caso e tempo verbal.
*   **O-3:** Manter um banco de dados persistente do vocabulário do usuário, rastreando cada palavra através de um sistema de status simples (Novo, Conhecido, Difícil).
*   **O-4:** Fornecer estatísticas de progresso, como o número de palavras novas por lição e o percentual de conhecimento de um texto.
*   **O-5:** Construir uma base de código modular e de fácil manutenção, que comece como uma aplicação de terminal (CLI) mas seja projetada para evoluir para uma interface gráfica (GUI) ou até mesmo uma aplicação web.

--------------------------------
2. REQUISITOS DO SISTEMA
--------------------------------

**2.1. Requisitos Funcionais (O que o sistema faz):**

*   **RF-01: Importação de Livros:**
    *   O usuário deve poder importar um livro a partir de um arquivo de texto (`.txt`).
    *   O sistema deve processar o texto, dividindo-o em lições (ex: por capítulos).
    *   Durante a importação, o sistema deve analisar todo o texto, identificar todos os tokens, extrair seus lemas e salvar essa estrutura pré-processada no banco de dados.
    *   Todos os lemas únicos do livro devem ser adicionados ao vocabulário geral do usuário com o status padrão "NOVO".

*   **RF-02: Gerenciamento de Vocabulário:**
    *   O sistema deve manter uma tabela única de vocabulário contendo o lema de cada palavra e seu status associado ao usuário.
    *   Os status possíveis para um lema são:
        *   **NOVO (NEW):** Palavra ainda não vista pelo usuário em um contexto de leitura.
        *   **CONHECIDO (KNOWN):** Palavra já visualizada pelo usuário.
        *   **DIFÍCIL (DIFFICULT):** Palavra que o usuário marcou ativamente para estudo.

*   **RF-03: Leitura Interativa:**
    *   O usuário deve poder selecionar um livro e uma lição para ler.
    *   O sistema deve exibir o texto da lição com cada palavra colorida de acordo com o status de seu lema no banco de dados (ex: Azul para NOVO, Verde para CONHECIDO, Amarelo para DIFÍCIL).
    *   Após uma palavra com status "NOVO" ser exibida pela primeira vez, seu status global deve ser atualizado para "CONHECIDO".

*   **RF-04: Interação com Palavras:**
    *   Durante a leitura, o usuário deve poder selecionar uma palavra do texto.
    *   Ao selecionar uma palavra, seu status global deve ser alterado para "DIFÍCIL".

*   **RF-05: Biblioteca e Estatísticas:**
    *   O usuário deve poder listar todos os livros e lições importados.
    *   Para cada lição, o sistema deve exibir estatísticas calculadas dinamicamente, como o número total de palavras únicas e quantas delas ainda são "NOVAS" para o usuário.

**2.2. Requisitos Não Funcionais (Como o sistema deve ser):**

*   **RNF-01: Desempenho:**
    *   A exibição de uma lição (leitura) deve ser praticamente instantânea, independentemente do tamanho do livro.
    *   A importação de um livro é um processo offline e pode ter um tempo de execução mais longo, pois envolve processamento de linguagem natural pesado.

*   **RNF-02: Usabilidade:**
    *   A versão inicial (MVP) deve ser totalmente funcional através de uma interface de linha de comando (CLI) clara e intuitiva.

*   **RNF-03: Manutenibilidade:**
    *   O código deve ser organizado em módulos com responsabilidades bem definidas (Princípio da Responsabilidade Única - SOLID).
    *   A arquitetura deve ter baixo acoplamento entre as camadas de apresentação, lógica de negócio e acesso a dados.

*   **RNF-04: Portabilidade:**
    *   A aplicação deve rodar em qualquer sistema operacional que suporte Python 3.
    *   As dependências devem ser gerenciadas através de um arquivo `requirements.txt`.

*   **RNF-05: Persistência de Dados:**
    *   Todos os dados do usuário (livros, vocabulário, progresso) devem ser armazenados localmente em um único arquivo de banco de dados (SQLite), garantindo portabilidade e backup fáceis.

-----------------------------------------
3. ARQUITETURA E MÉTODOS DE IMPLEMENTAÇÃO
-----------------------------------------

**3.1. Padrão Arquitetural: Monolito Modular**

A aplicação é implementada como um único executável (monolito), o que simplifica o desenvolvimento e a implantação. Internamente, o código é estruturado em camadas e módulos independentes para garantir alta manutenibilidade e testabilidade, seguindo os princípios de uma arquitetura limpa.

**3.2. Estrutura de Módulos (Camadas):**

*   **`main.py` (Camada de Apresentação):**
    *   Responsável pela interface com o usuário (CLI).
    *   Utiliza `argparse` para definir os comandos (`import`, `list`, `read`).
    *   Utiliza `colorama` para formatar a saída de texto colorido.
    *   Traduz as ações do usuário em chamadas para a camada de lógica de negócio (`core.py`). Não contém lógica de negócio.

*   **`core.py` (Camada de Lógica de Negócio / Orquestração):**
    *   Atua como o cérebro da aplicação, orquestrando as interações entre as outras camadas.
    *   Implementa os casos de uso definidos nos requisitos funcionais (ex: `import_book`, `get_renderable_lesson`).
    *   Não interage diretamente com bibliotecas externas (como spaCy) ou com o SQL; delega essas tarefas para as camadas apropriadas.

*   **`linguistics.py` (Camada de Serviço de Linguagem):**
    *   Encapsula toda a complexidade do Processamento de Linguagem Natural (PLN).
    *   Usa a biblioteca `spaCy` para carregar o modelo de linguagem (alemão).
    *   Sua única responsabilidade é receber um texto bruto e retornar uma lista estruturada de tokens, cada um com seu texto original, lema e se é uma palavra rastreável.
    *   Implementado como uma classe (`LinguisticsProcessor`) para encapsular o estado do modelo `nlp`.

*   **`database.py` (Camada de Acesso a Dados):**
    *   Responsável por toda a comunicação com o banco de dados SQLite.
    *   Contém funções para inicializar o banco de dados, inserir e consultar dados em todas as tabelas.
    *   Abstrai completamente a lógica SQL do resto da aplicação.

*   **`schema.sql` (Definição de Dados):**
    *   Arquivo SQL puro que define a estrutura das tabelas, mantendo o DDL (Data Definition Language) fora do código Python.

**3.3. Schema do Banco de Dados:**

*   **`vocabulary`:** Armazena o estado global de cada lema para o usuário. (PK: `lemma`).
*   **`books`:** Metadados sobre os livros importados. (PK: `id`).
*   **`lessons`:** Metadados sobre cada lição de um livro. (PK: `id`).
*   **`processed_tokens`:** Tabela central da arquitetura. Armazena cada token de cada lição de forma pré-processada, incluindo o texto original, o lema e sua posição. Isso torna a renderização da leitura extremamente eficiente. (PK: `id`).

**3.4. Tecnologia Utilizada:**

*   **Linguagem:** Python 3
*   **Processamento de Linguagem:** spaCy (com o modelo `de_core_news_sm`)
*   **Banco de Dados:** SQLite 3
*   **Interface CLI:** argparse, colorama

-----------------------------------------
4. FLUXO DE USO (MVP)
-----------------------------------------

1.  **Setup:**
    *   `pip install -r requirements.txt`
    *   `python -m spacy download de_core_news_sm`

2.  **Inicialização (Primeira vez):**
    *   `python main.py initdb`

3.  **Importação de um Livro:**
    *   `python main.py import /caminho/para/meu_livro.txt`

4.  **Visualização da Biblioteca:**
    *   `python main.py list`

5.  **Leitura de uma Lição:**
    *   `python main.py read <ID_DA_LIÇÃO>`

-----------------------------------------
5. PRÓXIMOS PASSOS E VISÃO FUTURA
-----------------------------------------

*   Desenvolvimento de uma Interface Gráfica (GUI) usando PyQt ou Flask+pywebview.
*   Suporte à importação de outros formatos (ex: PDF, EPUB).
*   Integração com APIs de dicionário para tradução instantânea.
*   Implementação de um sistema de repetição espaçada (SRS) para as palavras marcadas como "DIFÍCIL".
*   Dockerização do projeto para uma possível versão web com backend (Flask/NestJS) e frontend (Angular/React).