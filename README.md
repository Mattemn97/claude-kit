# Claude kit

Un metodo di lavoro per Claude Code: leggere poco, decidere da solo le cose piccole, verificare davvero, chiudere con un report chiaro.

## Cosa c'è

| File | A cosa serve | Quando pesa sui token |
|---|---|---|
| `AGENTS.md` | Modello da compilare: stack, comandi, regole del progetto e metodo di lavoro | A ogni sessione |
| `CLAUDE.md` | Collega Claude Code ad `AGENTS.md` | A ogni sessione, ma sono tre righe |
| `.claude/skills/implementa` | Dalla richiesta alla funzione finita e verificata | Solo quando serve |
| `.claude/skills/pubblica` | Commit, PR, merge e passaggio del deploy | Solo quando serve |
| `.claude/skills/proponi` | Cosa fare dopo, con una raccomandazione | Solo quando serve |
| `.agents/skills/` | 9 skill di processo: `scope`, `architect`, `develop`, `check`, `test`, `debug`, `document`, `sync`, `audit` | Solo se le scrivi, come `/develop` |
| `skills-lock.json` | Da dove vengono quelle 9 skill | Mai |
| `esempi/cocktail-library/` | Gli `AGENTS.md` veri della Cocktail Library, da usare come modello | Mai: non vengono installati |
| `installa.ps1` | Installa tutto in una repo | Mai |

## Installazione in un'altra repo

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\matte\Documents\GIT\claude-kit\installa.ps1" "C:\percorso\della\repo"
```

Lo script non sovrascrive niente:

- **Skill:** aggiunge quelle che mancano. Le 9 di processo vanno in `.agents/skills` per gli altri strumenti e in `.claude/skills` per Claude Code, dove partono solo se le scrivi.
- **`AGENTS.md`:** se la repo non ce l'ha, copia il modello; se ce l'ha, aggiunge solo la sezione "Come lavorare".
- **`CLAUDE.md`:** lo crea, oppure aggiunge il collegamento ad `AGENTS.md`.

Poi compila stack, comandi e regole in `AGENTS.md`, oppure chiedi a Claude: "Compila AGENTS.md leggendo la repo, solo quello che non si capisce dal codice."

Gli `AGENTS.md` della Cocktail Library servono solo come esempio: le loro regole valgono per quel progetto e copiate altrove farebbero sbagliare Claude.

## Come si usa

- "Aggiungi la ricerca per data": parte `implementa` da sola, oppure scrivi `/implementa`.
- "Fai il commit e mergia": `pubblica`.
- "Cosa faresti adesso?": `proponi`.
- Progetto nuovo o funzione grossa: `/audit` per preparare il contesto, `/scope` per il piano, `/architect` per le decisioni, `/develop` per costruire, `/check` e `/test` per verificare, `/sync` per aggiornare i documenti. Questo percorso è più rigoroso, ma consuma molti più token.

Le 9 skill di processo vengono da `jsmastery-pro/skills` e non hanno un file di licenza: va bene usarle per te, ma prima di pubblicare o condividere il kit controlla i permessi dell'autore.

## Cosa fa risparmiare di più

Queste abitudini contano quanto il kit:

- Tieni `AGENTS.md` corto e preciso: viene letto a ogni sessione, ma evita molte ricerche.
- Chiedi più cose insieme quando sono collegate: il codice letto una volta vale per tutte.
- Resta nella stessa sessione finché lavori sulla stessa area.
- Apri una sessione nuova quando cambi argomento.

## Limiti

Il kit trasmette il metodo, non il modello: i risultati dipendono anche da quale modello usi e da quanto è in ordine la repo. Non l'ho misurato con test comparativi, quindi il risparmio di token non è un numero garantito.
