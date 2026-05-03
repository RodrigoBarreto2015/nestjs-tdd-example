# rmotos

API backend para gestão de uma locadora de motos, construída com **NestJS**, **Prisma** e **PostgreSQL** (TimescaleDB), seguindo os princípios de **Domain-Driven Design (DDD)**.

---

## Sumário

- [Visão Geral](#visão-geral)
- [Tecnologias](#tecnologias)
- [Arquitetura](#arquitetura)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Banco de Dados](#banco-de-dados)
- [Pré-requisitos](#pré-requisitos)
- [Instalação e Execução](#instalação-e-execução)
- [Variáveis de Ambiente](#variáveis-de-ambiente)
- [Scripts Disponíveis](#scripts-disponíveis)
- [Endpoints](#endpoints)
- [Testes](#testes)

---

## Visão Geral

O **rmotos** é uma API REST que centraliza a operação de uma locadora de motocicletas. O sistema cobre:

- Cadastro e gestão de **veículos** com validações de domínio (placa, RENAVAM, chassi)
- Gestão de **clientes** e seus endereços
- **Contratos** de locação com parcelas e pagamentos
- **Rastreamento** em tempo real via dispositivos GPS (tracker)
- **Geofences** e alertas de eventos de rastreio
- Controle de acesso com **roles e permissões**
- **Auditoria** de ações e comandos

---

## Tecnologias

| Camada | Tecnologia |
|---|---|
| Framework | NestJS 11 |
| Linguagem | TypeScript 5 |
| ORM | Prisma 7 |
| Banco de dados | PostgreSQL 16 (TimescaleDB) |
| Autenticação | JWT + Passport |
| Validação | class-validator / class-transformer |
| Testes | Jest + Supertest |
| Container | Docker / Docker Compose |

---

## Arquitetura

O projeto segue **Domain-Driven Design (DDD)** com separação clara em camadas:

```
Interface (HTTP) → Application (Use Cases) → Domain (Entidades, VOs, Regras) → Infra (Prisma, DB)
```

Cada módulo de negócio (ex: `vehicle`) é organizado nas seguintes camadas:

- **`domain/`** — entidades, value objects, enums, exceções de domínio. Sem dependência de frameworks.
- **`application/`** — use cases e interfaces de repositório (ports).
- **`infra/`** — implementações concretas dos repositórios usando Prisma (adapters).
- **`interface/`** — controllers HTTP e DTOs.

O módulo `shared/` contém infraestrutura transversal: guard de domínio, exceção base, e filtros globais de exceção.

---

## Estrutura do Projeto

```
src/
├── shared/
│   ├── domain/
│   │   ├── exceptions/        # DomainException (base)
│   │   └── guards/            # Guard (validações genéricas)
│   ├── filters/               # Filtros globais de exceção HTTP
│   └── infra/
│       └── prisma/            # PrismaModule e PrismaService
│
├── vehicle/
│   ├── domain/
│   │   ├── entity/            # Vehicle (entidade de domínio)
│   │   ├── enums/             # VehicleStatus
│   │   ├── exceptions/        # Exceções de domínio do veículo
│   │   └── value-objects/     # Plate, Renavam, Chassi, Slug
│   ├── application/
│   │   ├── repositories/      # IVehicleRepository (interface/port)
│   │   └── use-cases/
│   │       └── create/        # CreateVehicleUseCase
│   ├── infra/
│   │   └── repositories/      # PrismaVehicleRepository (adapter)
│   ├── interface/
│   │   └── dto/               # CreateVehicleDto, VehicleController
│   └── vehicle.module.ts
│
├── app.module.ts
└── main.ts

prisma/
├── schema.prisma              # Schema completo do banco
└── migrations/                # Histórico de migrações

test/
└── app.e2e-spec.ts
```

---

## Banco de Dados

O schema é organizado em **5 schemas PostgreSQL**:

| Schema | Responsabilidade |
|---|---|
| `auth` | Usuários, roles, permissões |
| `core` | Clientes, endereços, veículos, dispositivos de rastreio |
| `rental` | Contratos, parcelas, pagamentos, documentos de encerramento |
| `tracking` | Posições, eventos, geofences, comandos de rastreador |
| `audit` | Logs de auditoria de ações e autenticação |

O banco utiliza **TimescaleDB** para otimizar o armazenamento e consulta de séries temporais como posições GPS e eventos de rastreio.

---

## Pré-requisitos

- [Node.js](https://nodejs.org/) >= 20
- [Docker](https://www.docker.com/) e Docker Compose
- npm

---

## Instalação e Execução

### 1. Clone o repositório

```bash
git clone <url-do-repositorio>
cd rmotos
```

### 2. Instale as dependências

```bash
npm install
```

### 3. Configure as variáveis de ambiente

```bash
cp .env.example .env
# Edite o .env com suas configurações
```

### 4. Suba o banco de dados

```bash
docker-compose up -d
```

### 5. Execute as migrações

```bash
npx prisma migrate deploy
```

### 6. Inicie a aplicação

```bash
# Desenvolvimento (hot reload)
npm run dev

# Produção
npm run build
npm run start:prod
```

A API estará disponível em `http://localhost:3000`.

---

## Variáveis de Ambiente

| Variável | Descrição | Exemplo |
|---|---|---|
| `DATABASE_URL` | Connection string do PostgreSQL | `postgresql://postgres:password@localhost:5432/rmotos_db` |
| `JWT_SECRET` | Chave secreta para assinar tokens JWT | `sua-chave-secreta` |
| `PORT` | Porta da aplicação (opcional) | `3000` |

---

## Scripts Disponíveis

| Comando | Descrição |
|---|---|
| `npm run dev` | Inicia em modo desenvolvimento com hot reload |
| `npm run build` | Compila o projeto para `dist/` |
| `npm run start:prod` | Inicia a versão compilada |
| `npm run test` | Executa testes unitários |
| `npm run test:watch` | Testes em modo watch |
| `npm run test:cov` | Testes com relatório de cobertura |
| `npm run test:e2e` | Executa testes end-to-end |
| `npm run lint` | Lint com correção automática |
| `npm run format` | Formata o código com Prettier |

---

## Endpoints

### Veículos

| Método | Rota | Descrição |
|---|---|---|
| `POST` | `/vehicles` | Cadastra um novo veículo |

**Body — POST /vehicles**

```json
{
  "plate": "ABC1D23",
  "renavam": "12345678901",
  "chassi": "9BWZZZ377VT004251",
  "brand": "Honda",
  "model": "CB 500F",
  "year": 2023,
  "color": "Preto"
}
```

> Mais endpoints serão documentados conforme o desenvolvimento avança.

---

## Testes

O projeto utiliza **Jest** para testes unitários e de integração.

```bash
# Unitários
npm run test

# End-to-end
npm run test:e2e

# Cobertura
npm run test:cov
```

Os testes unitários cobrem as entidades de domínio e value objects (plate, renavam, chassi, slug), garantindo que as regras de negócio sejam validadas de forma isolada.
