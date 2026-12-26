# Implementation plan — build dell'immagine su GitHub (eseguito)

## Obiettivo
La VM non deve più compilare il sito: l'immagine si costruisce su GitHub, si pubblica su `ghcr.io/rickymandich/riccardomandich`
e la VM la scarica con lo script generico `~/scripts/deploy-image.sh riccardomandich main`.

## Modifiche nella repo
- `.github/workflows/deploy.yml`: job `build` (ghcr.io) e `deploy`; i push di soli `.md` non fanno nulla.
- `docker-compose.yml`: `image: ghcr.io/rickymandich/riccardomandich:main`.
- `public/build` non è più in Git: gli asset arrivano dall'immagine tramite il volume `build_assets`, che nginx
  monta in `/var/www/build` (modificati `Dockerfile`, `entrypoint.sh`, nginx e i due compose).
- `deploy/post-deploy.sh`: migrazioni e riavvio di nginx.

## Da fare sulla VM PRIMA di unire la pull request
1. La cartella del sito non deve avere modifiche locali, altrimenti `deploy-image.sh` si ferma:
   `git -C ~/sites/riccardomandich status --short --untracked-files=no`
2. Se in `~/.ssh/authorized_keys` la chiave di questo sito ha `command="…/deploy.sh riccardomandich"`, cambiarlo in
   `command="/home/ubuntu/scripts/deploy-image.sh riccardomandich main"` (`vim ~/.ssh/authorized_keys`).
   Se non c'è nessun `command=`, non serve fare nulla. La chiave e i secret su GitHub restano gli stessi.
3. Con questo sito il `git pull` toglie `public/build` dalla cartella: se poi il download dell'immagine fallisce,
   CSS e JS restano mancanti finché il deploy non riesce. Conviene unire questa pull request dopo un altro sito,
   quando il download da ghcr.io è già stato provato.

## Dopo il primo deploy
- Se il job `deploy` fallisce con `unauthorized` o `pull access denied`: rendere pubblico il pacchetto su GitHub
  (Packages → Package settings), oppure fare `docker login ghcr.io` sulla VM; poi "Re-run failed jobs".
- `cd ~/sites/riccardomandich && docker compose ps` e controllare il sito nel browser.
