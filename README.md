# Exercicio 4 de Flutter — Lista de Tarefas (Todo)

Este exercício pratica gerenciamento de estado, persistência local e Material 3 no Flutter Web.

## Objetivo
Criar uma Lista de Tarefas (Todo) que:
- Adiciona, edita e exclui tarefas
- Marca tarefas como concluídas e alterna status
- Filtra por todas, pendentes e concluídas
- Persiste dados localmente com `shared_preferences` (no web, usa `localStorage`)

## Funcionalidades principais
- Material 3 com paleta refinada e Google Fonts (`Inter`).
- Filtro por status com `SegmentedButton` (Todas, Pendentes, Concluídas).
- Criação/edição via bottom sheets com validação.
- Cartões de tarefa com animações, menu contextual e feedback via `SnackBar`.
- Persistência local com `shared_preferences`.
- Cabeçalho com métricas (total, pendentes, concluídas) e gradiente.

## Como executar (Web)
Pré-requisitos: Flutter SDK instalado e navegador (Edge ou Chrome).

1. Instale as dependências:
 ```bash
  flutter pub get
  ```
2. Executar (Web server):
  ```bash
  flutter run -d web-server --web-port 4321
  ```
3. Acesse no navegador:
  - `http://localhost:4321`

### Caso encontre erro de conexão (AppConnectionException)
Alguns ambientes bloqueiam o websocket do serviço de debug. Use o modo web-server:

```bash
flutter clean
flutter pub get
flutter run -d web-server --web-port 5500
```

Abra `http://localhost:5500`. Observação: no dispositivo `web-server`, o debug completo requer a extensão Dart Debug Chrome; prefira Edge/Chrome quando possível.

### Dicas úteis
- Hot reload: pressione `r` no terminal.
- Hot restart: pressione `R` no terminal.
- Parar servidor: `q` no terminal.

## Estrutura do projeto
- `lib/main.dart`: Lista de Tarefas com persistência local e UI Material 3.
- `web/`: arquivos estáticos (HTML, ícones, manifesto).
- `pubspec.yaml`: dependências e configurações do Flutter.

## Link do repositório
`https://github.com/Caldonha/Exercicio-4-de-Flutter.git`

## Observações
- Este projeto foi adaptado para o Exercício 4: Lista de Tarefas (Todo).

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
