# Server

Servidor de uploads em FastAPI (`app.py`). Endpoints para enviar/baixar arquivos temporários, screenshots (.zip) e logs (.log).

## Requisitos

- Python 3.10+

## Instalação

```bash
# 1. Criar o ambiente virtual
python3 -m venv venv

# 2. Ativar o venv
source venv/bin/activate        # Linux / macOS
# venv\Scripts\activate         # Windows (PowerShell/CMD)

# 3. Instalar as dependências
pip install -r requirements.txt
```

## Rodar o server

```bash
# Desenvolvimento (recarrega ao salvar)
uvicorn app:app --reload

# Acessível na rede / produção simples
uvicorn app:app --host 0.0.0.0 --port 8000
```

Por padrão sobe em http://127.0.0.1:8000

- Documentação interativa: http://127.0.0.1:8000/docs

As pastas `uploads/`, `screenshots/` e `logs/` são criadas automaticamente no diretório onde o server é iniciado.

## Endpoints

| Método | Rota                   | Descrição                          |
|--------|------------------------|------------------------------------|
| POST   | `/upload-temp`         | Envia um arquivo temporário        |
| GET    | `/files/{nome}`        | Baixa um arquivo temporário        |
| POST   | `/upload-screenshot`   | Envia um `.zip` de screenshots     |
| GET    | `/screenshots/{nome}`  | Baixa um `.zip` de screenshots     |
| POST   | `/upload-log`          | Envia um arquivo `.log`            |
| GET    | `/logs/{nome}`         | Baixa um arquivo `.log`            |
