# Cocktail Library

## Stack

- **Language / Runtime**: JavaScript, Node.js
- **Framework**: Vue.js 3
- **Key dependencies**: Firebase, Tailwind CSS, @material/web, Pinia, Vue Router
- **Package manager**: npm

## Build approach

Skateboard (MVP Incrementale) (Ship the smallest complete product a real person would actually use, then grow it).

## Commands

```bash
# Install
npm install

# Dev server
npm run dev

# Build
npm run build

# Custom scripts
npm run sync:iba
npm run seed

# Lint / format
npm run lint
npm run format

# Test (unit con Vitest, e2e con Playwright su Firebase finto)
npm test
npm run test:e2e
npm run test:rules   # Firestore rules sull'emulatore: serve Java 21 e firebase-tools
```

## Specs

Stored in `docs/specs/`. Format: `docs/specs/NNNN-title.md`.

## Rules

- Utilizzo di componenti Material Web (`@material/web`) e utility Tailwind CSS per l'UI.
- Gestione dello stato tramite store Pinia isolati in `src/stores/`.
- Interazioni serverless via Firebase (Auth, Firestore, Cloud Functions).
- Estrazione della logica di business e API in file di servizio all'interno di `src/services/`.
- Preferire l'uso di composables (Vue Composition API) posti in `src/composables/`.
- Niente GitHub Actions: deploy dalla macchina locale. `npm run check` (lint, test, build) prima del merge; `npm run deploy` pubblica Hosting e `firestore.rules` (live); `npm run deploy:preview` pubblica un canale di anteprima di 7 giorni.
- Config locale: copia `.env.example` in `.env` e compila le variabili `VITE_FIREBASE_*` (servono anche per `npm run deploy`) e, se c'è, `VITE_COCKTAILDB_API_KEY` (chiave premium di TheCocktailDB). Le chiavi stanno solo nel `.env`, mai nel codice, nei test o nei commit.
- Sicurezza Firestore in `firestore.rules`: `cocktails` e `ingredients` leggibili da tutti, scrivibili solo con custom claim `admin`; `ratings` (medie dei voti) leggibili da tutti, scritti solo insieme al voto dell'utente in `ratings/{key}/votes/{uid}`; dati utente solo sotto `users/{uid}/**`, accessibili al proprietario. `sharedDrinks/{uid}_{drinkId}` (drink condivisi) leggibili da tutti, scritti solo dal proprietario. `profiles`, `bars` e `bars/{id}/menu` leggibili da tutti (spec 0005): il ruolo `owner` lo assegna solo l'admin, il menu lo scrivono proprietario e baristi dello staff. `reports` (spec 0006) li crea l'utente loggato, li leggono solo autore e admin; l'admin può eliminare drink condivisi, bar e menu segnalati. `feedback`, `clientErrors` e `usage` (spec 0009) li scrive anche l'ospite e li legge solo l'admin (il `feedback` anche il suo autore con account); `usage` cresce solo di +1. `events` (spec 0010) idem, solo con i nomi elencati nelle regole; `activity/{uid}` la scrive il suo utente e la legge anche l'admin. L'admin è il custom claim `admin` o l'email in `isAdmin()`, da tenere allineata con `ADMIN_EMAIL` in `src/services/profileService.js`.
- I componenti Material Web sono registrati globalmente in `src/main.js`, uno per uno (niente `all.js`, per il peso): un tag `md-*` nuovo va aggiunto lì.
- Colori solo tramite i token Tailwind (`text-ink`, `text-muted`, `bg-surface`, `border-line`, `text-danger`…) definiti come variabili CSS in `src/assets/main.css`, con la versione scura sotto `:root[data-theme='dark']`: niente esadecimali nei componenti, altrimenti il tema scuro si rompe. Testo su sfondo almeno 4,5:1.
- Un solo catalogo (spec 0007): home, ricerche, filtri e dispensa usano `listCatalog()` di `src/services/cocktailService.js`; niente ricerche dirette all'API in una vista, altrimenti i risultati tornano incoerenti. In `PANTRY_ITEMS` l'ordine conta (vince il primo pattern): ogni nome ambiguo nuovo va coperto in `tests/unit/pantryService.test.js`.
- I test e2e bloccano TheCocktailDB reale (`signIn` in `tests/e2e/helpers.js` risponde catalogo vuoto); un test che vuole dei drink usa `mockCocktailDb`.
- Tour di benvenuto (spec 0008): una sezione nuova nel menu va aggiunta a `TOUR_STEPS` in `src/services/onboardingService.js`. Nei test e2e il tour risulta già visto; per testarlo `signIn(page, user, { tour: true })`.
- Navigazione aperta agli ospiti (spec 0006): una rotta nuova è pubblica salvo `meta.requiresAuth`; dove serve un account mostrare `SignInPrompt` invece di nascondere la pagina. Ogni rotta ha `meta.title`.
- Visite ed errori (spec 0009, `src/services/monitoringService.js`) si registrano solo nella build e nei test e2e, mai in `npm run dev`; contano la rotta (`/drink/:id`), mai l'id. I test e2e che leggono tutto il Firestore finto devono ignorare `usage/`. Le istruzioni IBA in italiano stanno in `src/data/iba_methods_it.json`, descrizioni e nomi puliti degli ingredienti in `src/data/ingredient_descriptions_it.json` e `ingredient_names_it.json` (`aliases` unisce le varianti della stessa cosa; sezioni e profili sensoriali leggono il nome originale, `sourceName`), fuori dai file che `sync:iba` riscrive: un classico o un ingrediente nuovo va completato lì (lo controlla `tests/unit/cocktailService.test.js`).
- Menu dei bar (spec 0012): una voce nuova si sceglie da catalogo o creazioni (`MenuDrinkPicker`), mai scritta a mano; la voce tiene una copia di nome e ingredienti senza dosi, perché i clienti non leggono le creazioni personali. Le voci vecchie senza `drinkId` restano modificabili.
- Scoperta (spec 0013, `src/services/discoveryService.js`): drink del giorno, "Cosa bevo stasera?" e consigli si calcolano nel browser su `listCatalog()`. Nei test e2e il drink del giorno risulta chiuso, altrimenti il suo nome si scontra con quelli dei test; per testarlo `signIn(page, user, { daily: true })`.
- Menu ricchi (spec 0014): le foto stanno nella voce del menu come JPEG in base64 di massimo 100.000 caratteri (`compressPhoto`), perché sul piano Spark non c'è Storage; gli allergeni li indica il bar, non vanno dedotti dagli ingredienti. Le aperture del menu stanno in `bars/{id}/visits/{giorno}`, le scrive chiunque (+1), le legge chi gestisce il bar; `deleteBar` e l'export le comprendono.
- Aspetto dei bar (spec 0015): `src/services/barThemeService.js` ricava dal colore del bar i token della sua pagina pubblica e spinge ogni testo a 4,5:1 (lo controlla `tests/unit/barTheme.test.js`). È l'unico posto con colori esadecimali fuori dal CSS. Un token nuovo usato in `PublicMenuView` va aggiunto a `palette`; i token `--md-sys-color-*` vanno riscritti a parte perché si risolvono su `:root`. Una fantasia nuova va in `BAR_PATTERNS`, in `main.css` e in `firestore.rules`.
- Statistiche (spec 0010): un evento nuovo va aggiunto sia a `EVENTS` in `src/services/statsService.js` sia ai nomi ammessi in `firestore.rules` (`match /events`); si traccia con `trackEvent`, che ignora `npm run dev` e l'admin.
- Vocabolario da barman (spec 0011) solo in `src/services/mixologyService.js`: sezioni degli ingredienti (anche dispensa e ingredienti personali), bicchieri, ghiaccio, guarnizioni, occasioni e deduzioni. In `RULES` l'ordine conta (vince la prima sezione): i casi ambigui vanno coperti in `tests/unit/mixology.test.js`. I drink di TheCocktailDB sono troppi per una revisione a mano: quello che manca lo ipotizza `completeServing` da bicchiere, ingredienti e categoria, e la scheda dice che sono ipotesi. Una regola nuova va provata sui drink famosi (una parola dentro l'altra inganna: `pineapple` contiene `apple`). I classici IBA hanno la scheda rivista in `src/data/iba_service_it.json`, che vince sulle deduzioni, e la descrizione in `src/data/iba_descriptions_it.json`: un classico nuovo va aggiunto lì. Le righe delle ricette del catalogo si traducono solo a video (`src/services/recipeTextService.js`, prop `translate` di `RecipeIngredients`): dispensa, radar, dosi e gradazione leggono l'originale inglese, che non va tradotto nei dati. Un campo nuovo dei drink condivisi va aggiunto anche a `hasOnly` di `sharedDrinks` in `firestore.rules`.
- Radar: scala vera 1–10, 1 al centro e 10 sul bordo (`radarRadius` in `src/services/sensoryService.js`). Le stime dei drink sono medie per volume allungate per asse (`AXIS_TOP`): il classico IBA più forte su un asse fa 10. Se cambi le regole degli ingredienti, ricalcola `AXIS_TOP` (lo controlla `tests/unit/sensory.test.js`).
- Layout su PC: le pagine con liste usano `max-w-page` e le griglie `lg:grid-cols-cards` (o `cards-sm`, `charts`, `maps` in `tailwind.config.js`): schermo più largo vuol dire più card per riga, non card più grandi. Form e testi lunghi restano stretti per leggibilità. Lo controlla `tests/e2e/layout.spec.js`.
- Una sottocollezione nuova sotto `users/{uid}` va aggiunta a `USER_COLLECTIONS` in `src/services/accountService.js` (export ed eliminazione account). `public/sw.js` riceve dalla build l'elenco degli asset (plugin `swManifest` in `vite.config.js`): il segnaposto `const BUILD = …` va lasciato com'è. Le icone si rigenerano con `node scripts/generate-icons.js`.

## Agent skills


## Context files

- I test e2e usano `vite.config.e2e.js`, che sostituisce `firebase/*` con i fake in `tests/e2e/fakes/`: ogni funzione Firebase nuova usata in `src/` va aggiunta anche lì. Le Firestore rules non sono emulate lì: si testano a parte in `tests/rules/firestore.rules.test.js` con `npm run test:rules`, e `npm run deploy` le pubblica.

- [scripts/AGENTS.md](scripts/AGENTS.md): pipeline dati IBA (sync, profili sensoriali, seed Firestore) e i suoi rischi

<!-- Nested AGENTS.md files are listed here as they are created -->

_Drafted by /audit from the repo, worth a quick human pass. Edit freely: once a line stops matching this draft, later runs treat it as curated and will flag rather than overwrite it._

