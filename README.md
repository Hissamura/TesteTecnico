# 🚀 Teste Técnico - Sistema de Gestão de Funcionários

Este projeto consiste em uma API desenvolvida em **Java com Spring Boot** para gerenciamento de funcionários.
A aplicação foi construída como parte de um teste técnico, com foco em boas práticas de desenvolvimento backend, organização de código e utilização de containers Docker.

---

## 📌 Tecnologias utilizadas

* Java 11+
* Spring Boot
* Maven
* Docker
* REST API

---

## 📂 Estrutura do Projeto

```
.
├── src/                # Código-fonte da aplicação
├── .mvn/               # Wrapper do Maven
├── Dockerfile          # Configuração para container Docker
├── pom.xml             # Gerenciador de dependências Maven
└── README.md
```

---

## ⚙️ Pré-requisitos

Antes de iniciar, você precisa ter instalado:

* Java 11 ou superior
* Maven (ou utilizar o wrapper incluído)
* Docker (opcional, para execução via container)

---

## ▶️ Executando o projeto

### 💻 Rodando localmente (IDE)

1. Clone o repositório:

```bash
git clone https://github.com/Hissamura/TesteTecnico.git
```

2. Importe o projeto na sua IDE (IntelliJ, Eclipse, VS Code, etc.)

3. Execute a classe principal:

```
TechApplication.java
```

4. Acesse no navegador:

```
http://localhost:8080
```

---

### 🐳 Rodando com Docker

1. Build da imagem:

```bash
docker build -t api:release .
```

2. Subir o container:

```bash
docker run -d --name api_container -p 8080:8080 api:release
```

3. Acesse:

```
http://localhost:8080/API
```

---

## 📖 Documentação da API

Após iniciar a aplicação, a documentação pode ser acessada em:

```
http://localhost:8080
```

---

## 🧪 Funcionalidades

* Cadastro de funcionários
* Consulta de dados
* Manipulação via API REST
* Estrutura pronta para expansão

---

## 🐳 Docker

O projeto já possui suporte a containerização, permitindo:

* Execução isolada
* Facilidade de deploy
* Padronização de ambiente

---

## 📈 Melhorias futuras

* Implementação de testes automatizados
* Integração com banco de dados relacional
* Autenticação e autorização (JWT)
* Documentação com Swagger/OpenAPI
* CI/CD

---

## 👨‍💻 Autor

Desenvolvido por **Guilherme Hissamura**

---

## 📄 Licença

Este projeto foi desenvolvido para fins de avaliação técnica.
