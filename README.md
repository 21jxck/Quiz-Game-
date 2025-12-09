# QUIZ GAME – JACOPO OLIVO

## DESCRIZIONE

**Quiz Game** è un'applicazione Flutter che permette di giocare a quiz a scelta multipla con domande prese da Open Trivia Database (https://opentdb.com).

L'interfaccia dell'app mostra:
- La schermata **Home** con le istruzioni iniziali,
- La schermata **Gioca** per impostare il numero di domande e la difficoltà,
- La schermata **Quiz** per rispondere alle domande e visualizzare il punteggio in tempo reale,
- La schermata **Risultato** con il punteggio finale e opzioni per tornare alla Home o ricominciare.

## FUNZIONAMENTO

L'app utilizza **HTTP request** per recuperare le domande in formato JSON e le trasforma in oggetti **Question** con:
- **text** → testo della domanda,
- **options** → lista di possibili risposte (mescolate casualmente),
- **correct** → risposta corretta.

**Funzionalità principali**:
- Scelta del numero di domande (5, 10, 15),
- Scelta della difficoltà (Qualsiasi, Facile, Media, Difficile),
- Selezione di una risposta con evidenziazione dei colori (verde = corretta, rosso = errata),
- Conteggio automatico del punteggio,
- Navigazione verso la schermata finale con possibilità di ricominciare.

## STRUTTURA DEL CODICE

Il progetto si basa su diverse classi principali:

**QuizApp**
- Estende *StatelessWidget*,
- Configura il tema, le route principali e il titolo dell'app.

**Question**
- Modello dati per una domanda.

**NetworkUtil**
- Gestisce le chiamate HTTP per recuperare il JSON delle domande.

**TriviaService**
- Recupera le domande da Open Trivia Database,
- Decodifica HTML entities presenti nel testo.

**MainTabs**
- Estende *StatefulWidget*,
- Gestisce la navigazione tra **Home** e **StartQuizPage** tramite BottomNavigationBar.

**StartQuizPage**
- Permette di impostare numero domande e difficoltà,
- Avvia il quiz passando i parametri alla schermata QuizScreen.

**QuizScreen**
- Mostra le domande e le opzioni di risposta,
- Gestisce la logica di selezione risposta, punteggio e navigazione alla domanda successiva.

**ResultScreen**
- Mostra il punteggio finale,
- Offre opzioni per tornare alla Home o ricominciare il quiz.

## REQUISITI DELL’APP

Per eseguire il progetto servono:
- [Flutter SDK](https://docs.flutter.dev/get-started/install),
- Dart SDK (incluso in Flutter),
- Un editor come **Android Studio** o **Visual Studio Code**,
- Un emulatore o dispositivo fisico per il test.

## ALL'AVVIO

Dopo aver clonato o copiato il progetto:
```bash
flutter pub get
flutter run
```

## AUTORE 
Sviluppo del progetto a cura di **Jacopo Olivo**, 5IB ITIS C. Zuccante - TPSIT 2025/26
