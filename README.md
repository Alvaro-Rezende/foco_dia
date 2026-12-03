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
Como Reproduzir e Executar
Pré-requisitos
Flutter SDK (canal stable) e Dart SDK instalados

Android Studio / Emulador Android (API 37) ou dispositivo físico

1. Clonar e instalar dependências
Bash
git clone [https://github.com/Alvaro-Rezende/foco_dia.git](https://github.com/Alvaro-Rezende/foco_dia.git)
cd foco_dia
flutter pub get
2. Verificação de qualidade e testes
Bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --reporter expanded
3. Executar a aplicação e o teste de integração E2E
Com um emulador Android ativo:

Bash
flutter run
flutter test integration_test/app_test.dart -d <ID_DO_DISPOSITIVO>
4. Gerar APK e App Bundle (AAB) de Release
As chaves de assinatura (android/key.properties e android/app/release-key.jks) permanecem fora do controlo de versão via .gitignore. Para gerar os binários de produção:

Bash
flutter build apk --release
flutter build appbundle --release

---

## 2. Pacote de Informações Técnicas (Para enviar à pessoa que vai montar o PDF)

Envie exatamente este bloco junto com a pasta de prints:

### Dados Gerais do Projeto
* **Nome do Aplicativo:** FocoDia
* **Instituição / Disciplina:** Centro Universitário de Lavras (UNILAVRAS) — Desenvolvimento Mobile II (2º Semestre / 2026)
* **Repositório GitHub:** `[https://github.com/Alvaro-Rezende/foco_dia](https://github.com/Alvaro-Rezende/foco_dia)`
* **Versão do App (`pubspec.yaml`):** `1.0.0+1` (`versionName 1.0.0`, `versionCode 1`)
* **Ambiente Android:** `compileSdk 37`, NDK `28.2.13676358`, CMake `3.22.1`, testado no emulador `Medium_Phone_API_37.0` (`emulator-5554`, Android 17)
* **Projeto Firebase:** `foco-dia-m2` (Authentication por E-mail/Senha + Cloud Firestore)

### Integrantes e Divisão de Tarefas (Lembrar de incluir as matrículas na capa)
* **Álvaro Rezende Martimiano:** Arquitetura MVVM, configuração Firebase (Authentication e Firestore), regras de segurança por UID, build de release assinado e integração E2E[cite: 29].
* **Henrique Pedrozo Silva:** Integração do serviço Web meteorológico (Open-Meteo), tratamento de falhas de rede/HTTP e persistência local offline[cite: 29].
* **Sthefany Luizy:** Interface do utilizador (Views e estados), recurso nativo de câmara (`image_picker`) e gestão de permissões (`permission_handler`)[cite: 29].
* **João Luiz Resende Fraz:** Suíte de testes unitários e de widget (`flutter_test`), análise estática (`flutter analyze`) e revisão da documentação[cite: 29].

### Detalhes Técnicos para as Seções do Relatório
* **Arquitetura MVVM:** `View` (telas sem imports de Firebase/HTTP/plugins) $\rightarrow$ `ViewModel` (`ChangeNotifier` gerindo estados) $\rightarrow$ `Repository` (coordena remoto e cache local) $\rightarrow$ `Service / Source` (chamadas externas e conversão de exceções em `AppFailure`).
* **Serviço Web (Clima):** Consome API Open-Meteo via `http`. Trata falhas de servidor (ex.: HTTP 400) e falta de conexão (`"Sem conexão para atualizar a previsão do tempo."`) com botão `"Tentar novamente"`[cite: 1, 28].
* **Cache Local / Offline:** Serializa as tarefas em JSON por conta (`shared_preferences`). Em Modo Avião, exibe os dados guardados localmente com o banner amarelo `"Modo offline — dados salvos às 17:03"`. Ao fazer logout, o cache é limpo.
* **Autenticação e Regras do Firestore (`firestore.rules`):**
  * Conta principal de teste: `teste.m2@unilavras.edu.br` | UID: `wycsSHY6Q4fBIFDyc6kMq1CUlt82`[cite: 8]
  * Segunda conta para teste de isolamento: `outro.m2@unilavras.edu.br` | UID: `ZEAqnNBSxBPdwXR70lfbSs8`[cite: 8, 25]
  * Código publicado em `firestore.rules` (linhas 4 a 7):
```javascript
match /tarefas/{tarefaId} {
  allow read, update, delete: if request.auth != null && request.auth.uid == resource.data.ownerId;
  allow create: if request.auth != null && request.auth.uid == request.resource.data.ownerId;
}
