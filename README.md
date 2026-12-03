# FocoDia — Gestão de Tarefas Conectada com Contexto Climático

Aplicação móvel desenvolvida em **Flutter** seguindo a arquitetura **MVVM (Model-View-ViewModel)** para o trabalho final de **Desenvolvimento Mobile II** (Centro Universitário de Lavras — UNILAVRAS).

## Autoria e Divisão de Responsabilidades
* **Álvaro Rezende Martimiano** — Arquitetura MVVM, configuração Firebase (Authentication e Cloud Firestore), regras de segurança por UID, build de release assinado e integração E2E.
* **Henrique Pedrozo Silva** — Integração do serviço Web meteorológico (Open-Meteo), tratamento de falhas de rede/HTTP e persistência local offline (cache por utilizador).
* **Sthefany Luizy** — Interface do utilizador (Views e estados selados), recurso nativo de câmara/galeria (`image_picker` e `permission_handler`) e gestão de permissões Android.
* **João Luiz Resende Fraz** — Suíte de testes unitários e de widget (`flutter_test`), análise estática (`flutter analyze`) e documentação técnica.

---

## Funcionalidades Principais
1. **Autenticação e Sessão Persistente:** Registo, login e logout via Firebase Authentication (e-mail/senha) com isolamento de dados por `UID`.
2. **CRUD de Tarefas no Cloud Firestore:** Criação, listagem, edição, conclusão e remoção de tarefas vinculadas ao `ownerId` do utilizador autenticado.
3. **Contexto Meteorológico (Serviço Web):** Consulta assíncrona via HTTP à API Open-Meteo com estados explícitos de carregamento, sucesso, vazio e erro com botão de recuperação (*Tentar novamente*).
4. **Modo Offline e Cache Local:** Armazenamento local em JSON por conta (`shared_preferences`), sinalizando visualmente a origem em cache e o horário da última sincronização quando sem rede.
5. **Recurso Nativo (Câmara / Anexo):** Anexo opcional de fotografia às tarefas com verificação de permissão em tempo de execução, tratamento de negação e persistência no armazenamento privado da aplicação.

---

## Estrutura do Projeto (Arquitetura MVVM)
```text
lib/
├── core/                # Tratamento padronizado de exceções (AppFailure)
├── features/
│   ├── anexos/          # Serviço nativo de câmara e armazenamento local (ImagemService)
│   ├── auth/            # Autenticação, AuthGate e SessionViewModel
│   ├── clima/           # Consumo da API meteorológica (ClimaService)
│   └── tarefas/         # Views, TarefasViewModel, TarefasRepository, Firestore e Cache local
└── main.dart            # Inicialização do Firebase e injeção de dependências
