# Doors
par Gabriel JOUROUNOV

**Doors** est un système d'exploitation minimaliste développé de zéro à but pédagogique, articulé autour d'un noyau écrit en langage **C** et d'une couche d'amorçage en **Assembleur**.

> *Un clin d'œil assumé à Windows, conçu avant tout pour comprendre concrètement ce qui se passe entre le matériel et le logiciel au démarrage d'un ordinateur.*

![Interface de Doors](SCREENSHOTS/Capture_d_ecran_2026-12-09_081945.png)

## Objectifs du projet
- Comprendre le processus d'amorçage d'un processeur (Bootloader) et le passage au noyau.
- Développer un environnement autonome en **C** sans dépendre d'un système d'exploitation hôte.
- Concevoir à terme un shell interactif capable d'interpréter et d'exécuter des commandes utilisateur.

## État d'avancement et fonctionnalités actuelles
Le projet est en cours de développement actif. Les briques fondamentales d'entrée/sortie (I/O) sont fonctionnelles :
- **Amorçage système :** Initialisation bas niveau en Assembleur et passage au code noyau en C.
- **Affichage console :** Écriture directe à l'écran sans bibliothèque standard.
- **Gestion du clavier :** Capture des frappes clavier et affichage interactif des caractères saisis en temps réel.

## Compilation et exécution

```bash
git clone https://github.com/Meandnotu/Doors.git
cd Doors
make run
```

## Prochaines étapes (Roadmap)
- [ ] Stockage de la saisie dans un tampon mémoire (*input buffer*) jusqu'à l'appui sur la touche `Entrée`.
- [ ] Implémentation d'un analyseur lexical (*parser*) pour reconnaître les mots-clés.
- [ ] Ajout des premières commandes système (`help`, `clear`, `info`).
- [ ] Gestion basique de la mémoire et documentation détaillée de l'architecture des fichiers.

## Démarche et outils utilisés
- **Langages :** C (noyau et logique d'entrées/sorties), Assembleur (amorçage).
- **Environnement :** Linux, compilation croisée et émulation (QEMU).
- **Note méthodologique :** L'architecture globale et l'intégralité du code en C ont été conçus et codés par mes soins. J'ai utilisé Claude AI comme support pédagogique pour comprendre certaines subtilités de la syntaxe Assembleur lors de la phase d'amorçage.
