# Scripts dati

## Overview

Script Node (ESM) che costruiscono il catalogo locale IBA in `src/data/` e lo caricano su Firestore. Girano in Node, non nel browser: usano `node:fs` e, per il seed, `firebase-admin` con credenziali di servizio.

## Key files

| File | Owns |
|---|---|
| `sync-iba-catalog.js` | Scarica i cocktail ufficiali da iba-world.com e riscrive da zero `src/data/cocktails_iba.json` e `src/data/ingredients.json` |
| `prepare-data-json.js` | Arricchisce i due JSON con i profili sensoriali (radar) calcolati da `src/services/sensoryService.js`; nessuna scrittura su Firebase |
| `seed-firestore.js` | Carica `src/data/*.json` nelle collection Firestore `ingredients` e `cocktails` |

## Commands

```bash
npm run sync:iba                  # 1. scarica il catalogo IBA
node scripts/prepare-data-json.js # 2. calcola i profili sensoriali (non ha uno script npm)
npm run seed                      # 3. carica su Firestore
```

## Conventions

- Ordine della pipeline: `sync:iba`, poi `prepare-data-json.js`, poi `seed`.
- `prepare-data-json.js` importa `src/services/sensoryService.js`: quel file deve restare JavaScript puro (niente Vue, niente API del browser, niente import di Firebase), altrimenti lo script si rompe.
- Il seed usa `GOOGLE_APPLICATION_CREDENTIALS`, oppure `FIREBASE_SERVICE_ACCOUNT` (JSON inline), altrimenti le Application Default Credentials. Progetto: `GCLOUD_PROJECT`, di default `my-cocktail-library`.

## Gotchas

- `sync:iba` sovrascrive interamente i JSON in `src/data/`: ogni modifica o arricchimento fatto a mano lì va perso. Dopo un sync rilancia `prepare-data-json.js`.
- `seed` è distruttivo: cancella da Firestore ogni documento di `cocktails` e `ingredients` che non esiste nei JSON locali. Scrive sul progetto reale, non su un emulatore.
- Il formato dei campi di drink e ingredienti è descritto in `docs/GUIDA_DATI.md`.

_Drafted by /audit from the repo, worth a quick human pass. Edit freely: once a line stops matching this draft, later runs treat it as curated and will flag rather than overwrite it._
