# Prototipo de referencia: Etsa y el demonio Iwia (versión edits51, 11 dic 2026)

- fuente/etsa_iwia.tsx: código fuente completo del prototipo publicado (módulo React + canvas 2D).
  Sprites (píxel art en texto), mapas (arreglo M de casillas), diálogos, códice y lógica están dentro.
  Los ganchos de prueba están en `window.__etsa` (busca `const api = {` cerca de la línea 4492; solo existen con ?debug=1):
  map(), state(), go(i), warp(x,y), P, feas(), R(), ents(), npcs(), done(), iw(), camp(), dove(),
  touch(), touchLay(), setTouch(v), tut(n), tutGo(n), tutSkip(), clearOv(), cineSt(), cineTo(si,li), sun(), hl().
- build/game.js + build/index.html: el mismo juego compilado a JS plano. Abre index.html en un navegador
  (lienzo de 1280x720); expone `createGame(canvas, box)` y luego `window.__etsa`.
- pruebas/: scripts de puppeteer que usé para jugar automáticamente y medir (bot41.js, mini_bot3.js, cine_test.js).
  Apuntan a rutas de mi computadora; ajusta la ruta de index.html antes de correrlos.
- DURACIONES.md: duración medida por nivel (total 14:51).

- edits45/: la versión anterior (fase 1) del código y de referencia_mapas.json, para comparar.
- fuente/edits51.py: el script de cambios que el bot aplicó sobre edits50 para llegar a edits51.
- referencia/referencia_mapas.json: mapas de las etapas jugables de edits51 (generado con ?debug=1 y __etsa.map()).
