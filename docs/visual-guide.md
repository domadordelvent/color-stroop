# Referència visual per als jocs cognitius

## Composició

En un espai lògic de 960 × 640, centra una columna de 736 unitats. Deixa 16 unitats entre blocs i 14 entre controls. El contenidor s’expandeix amb la finestra i manté les proporcions.

- A la portada, presenta l’àrea d’entrenament amb el cervell, el títol i una instrucció breu. Reserva la dreta per a una il·lustració que expliqui la tasca.
- Mostra un exemple localitzat amb l’estímul a l’esquerra i la resposta a la dreta. Identifica amb text cada regla quan n’hi hagi més d’una.
- Alinea els selectors i l’acció principal a sota. Mantén visibles els noms dels controls al costat dels pictogrames.
- Durant la tasca, reserva el centre per a l’estímul i deixa la barra de progrés de 6 unitats fora d’aquesta zona. Conserva la posició dels botons entre respostes. Evita animacions, il·lustracions i transicions sobre l’estímul.
- Al resum, acompanya l’anell de precisió amb el valor numèric. Mostra encerts, errors, puntuació i temps amb les seves unitats. Adapta les mètriques a cada joc.

## Estil

Utilitza DejaVu Sans. El títol inicial fa 49 unitats, el del resum 40, les instruccions 19, els controls 18 i les etiquetes 16. Reserva les mides més grans per als estímuls. Els pictogrames SVG mesuren 22 unitats amb traç d’1,65 sobre una quadrícula de 24.

| Ús | Color |
| --- | --- |
| Fons | #14202B |
| Panell i vora | #1C3041 i #354C5F |
| Text i text secundari | #F1F6FC i #ADC1D2 |
| Acció i progrés | #83DDC8 i #76CBB9 |
| Error, puntuació i temps | #F1ACA8, #EAD199 i #75B9F1 |

Els colors dels estímuls són propis de cada joc. Mantén-los independents de la paleta decorativa. Reutilitza els SVG de `icons/` i els estils de `visuals.gd`. La portada i el resum es dibuixen a `overview.gd`. Comprova les cadenes més llargues en cada idioma i els estats de focus abans d’exportar.
