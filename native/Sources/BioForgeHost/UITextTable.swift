// The port's own texts in German, French and Spanish, looked up by their English wording (UIText). A text missing here stays English.
// Keep `{0}`, `{1}`… in every translation. The settings screen of the Windows and Linux shell draws in the game's SMALL.FNT, capitals only:
// accents are drawn as marks over the plain letter and ß as SS there, so its texts (the screen's own, the controls, key and button names)
// stay short and plain. German follows Apple's German menu terms on the Mac (Ablage, Darstellung, Einstellungen …) and Windows' key names.
enum UITextTable {
    /// English -> [German, French, Spanish]
    static let entries: [String: [String]] = [
        "About {0}":
            ["Über {0}", "À propos de {0}", "Acerca de {0}"],
        "Settings…":
            ["Einstellungen …", "Réglages…", "Ajustes…"],
        "Hide {0}":
            ["{0} ausblenden", "Masquer {0}", "Ocultar {0}"],
        "Hide Others":
            ["Andere ausblenden", "Masquer les autres", "Ocultar otros"],
        "Show All":
            ["Alle einblenden", "Tout afficher", "Mostrar todo"],
        "Quit {0}":
            ["{0} beenden", "Quitter {0}", "Salir de {0}"],
        "File":
            ["Ablage", "Fichier", "Archivo"],
        "Open Game Folder…":
            ["Spielordner öffnen …", "Ouvrir le dossier du jeu…", "Abrir carpeta del juego…"],
        "Open Autosave…":
            ["Automatische Sicherung öffnen …", "Ouvrir une sauvegarde auto…", "Abrir autoguardado…"],
        "Close Window":
            ["Fenster schließen", "Fermer la fenêtre", "Cerrar ventana"],
        "Game":
            ["Spiel", "Jeu", "Juego"],
        "New Game":
            ["Neues Spiel", "Nouvelle partie", "Nueva partida"],
        "Mute":
            ["Ton aus", "Couper le son", "Silenciar"],
        "Music Device":
            ["Musikgerät", "Périphérique musical", "Dispositivo de música"],
        "Language":
            ["Sprache", "Langue", "Idioma"],
        "View":
            ["Darstellung", "Présentation", "Visualización"],
        "Correct Aspect Ratio":
            ["Seitenverhältnis korrigieren", "Corriger le format d’image", "Corregir relación de aspecto"],
        "High-Resolution Art":
            ["Hochauflösende Grafik", "Graphismes haute résolution", "Gráficos de alta resolución"],
        "Readable Text":
            ["Lesbarer Text", "Texte lisible", "Texto legible"],
        "Off":
            ["Aus", "Désactivé", "Desactivado"],
        "On":
            ["An", "Activé", "Activado"],
        "Stop Building":
            ["Erstellung stoppen", "Arrêter la création", "Detener la creación"],
        "Show Build Progress":
            ["Fortschritt anzeigen", "Afficher la progression", "Mostrar progreso"],
        "Pause Animation":
            ["Animation anhalten", "Mettre l’animation en pause", "Pausar animación"],
        "Resume Animation":
            ["Animation fortsetzen", "Reprendre l’animation", "Reanudar animación"],
        "Previous Camera":
            ["Vorherige Kamera", "Caméra précédente", "Cámara anterior"],
        "Next Camera":
            ["Nächste Kamera", "Caméra suivante", "Cámara siguiente"],
        "Enter Full Screen":
            ["Vollbildmodus aktivieren", "Activer le mode plein écran", "Entrar en pantalla completa"],
        "Exit Full Screen":
            ["Vollbildmodus beenden", "Quitter le mode plein écran", "Salir de pantalla completa"],
        "Window":
            ["Fenster", "Fenêtre", "Ventana"],
        "Minimize":
            ["Im Dock ablegen", "Placer dans le Dock", "Minimizar"],
        "Zoom":
            ["Zoomen", "Réduire/agrandir", "Zoom"],
        "Bring All to Front":
            ["Alle nach vorne bringen", "Tout ramener au premier plan", "Traer todo al frente"],
        "Help":
            ["Hilfe", "Aide", "Ayuda"],
        "{0} Help":
            ["{0}-Hilfe", "Aide {0}", "Ayuda de {0}"],
        "Keyboard Controls…":
            ["Tastaturbelegung …", "Commandes du clavier…", "Controles del teclado…"],
        "Report a Bug…":
            ["Fehler melden …", "Signaler un bug…", "Informar de un error…"],
        "Choose your BioForge game folder":
            ["Wähle deinen BioForge-Spielordner", "Choisissez votre dossier de jeu BioForge", "Elige tu carpeta del juego BioForge"],
        "The folder that contains BIOFORGE.EXE and ROOMS. Game data is never bundled with the app.":
            ["Der Ordner mit BIOFORGE.EXE und ROOMS. Die Spieldaten sind nie in der App enthalten.", "Le dossier qui contient BIOFORGE.EXE et ROOMS. Les données du jeu ne sont jamais fournies avec l’app.", "La carpeta que contiene BIOFORGE.EXE y ROOMS. Los datos del juego nunca vienen con la app."],
        "Choose":
            ["Auswählen", "Choisir", "Elegir"],
        "Choose your BioForge game folder, the one that contains BIOFORGE.EXE and ROOMS.":
            ["Wähle deinen BioForge-Spielordner, den mit BIOFORGE.EXE und ROOMS.", "Choisissez votre dossier de jeu BioForge, celui qui contient BIOFORGE.EXE et ROOMS.", "Elige tu carpeta del juego BioForge, la que contiene BIOFORGE.EXE y ROOMS."],
        "Build high-resolution art?":
            ["Hochauflösende Grafik erstellen?", "Créer les graphismes haute résolution ?", "¿Crear gráficos de alta resolución?"],
        "BioForge can repaint the rooms and characters at 2x or 4x on this Mac from your game files, keeping the original pixel-art look. It takes about 12 minutes on an Apple M4 Pro (longer on older Macs, plus about 2 minutes the first time to prepare) and about 115 MB (2x) or 300 MB (4x). You can play while it builds; rooms switch to the new art as they’re ready. You can also do this later in View > High-Resolution Art.":
            ["BioForge kann Räume und Figuren auf diesem Mac aus deinen Spieldateien in 2x oder 4x neu zeichnen, im Pixel-Art-Stil des Originals. Das dauert auf einem Apple M4 Pro etwa 12 Minuten (auf älteren Macs länger, beim ersten Mal plus etwa 2 Minuten Vorbereitung) und braucht etwa 115 MB (2x) oder 300 MB (4x). Du kannst währenddessen spielen; fertige Räume wechseln sofort zur neuen Grafik. Du kannst das auch später unter „Darstellung > Hochauflösende Grafik“ tun.", "BioForge peut redessiner les pièces et les personnages en 2x ou 4x sur ce Mac à partir de vos fichiers de jeu, en gardant l’aspect pixel art d’origine. Cela prend environ 12 minutes sur un Apple M4 Pro (plus sur les Mac plus anciens, plus environ 2 minutes de préparation la première fois) et environ 115 Mo (2x) ou 300 Mo (4x). Vous pouvez jouer pendant la création ; les pièces passent aux nouveaux graphismes dès qu’elles sont prêtes. Vous pouvez aussi le faire plus tard dans Présentation > Graphismes haute résolution.", "BioForge puede redibujar las salas y los personajes a 2x o 4x en este Mac a partir de tus archivos del juego, conservando el aspecto pixel art original. Tarda unos 12 minutos en un Apple M4 Pro (más en Mac más antiguos, más unos 2 minutos de preparación la primera vez) y ocupa unos 115 MB (2x) o 300 MB (4x). Puedes jugar mientras se crea; las salas pasan a los nuevos gráficos en cuanto están listas. También puedes hacerlo más tarde en Visualización > Gráficos de alta resolución."],
        "Build 2x":
            ["2x erstellen", "Créer en 2x", "Crear a 2x"],
        "Build 4x":
            ["4x erstellen", "Créer en 4x", "Crear a 4x"],
        "Not Now":
            ["Nicht jetzt", "Plus tard", "Ahora no"],
        "OK":
            ["OK", "OK", "Aceptar"],
        "Build":
            ["Erstellen", "Créer", "Crear"],
        "This copy of BioForge can’t build {0}x art.":
            ["Diese BioForge-Version kann keine {0}x-Grafik erstellen.", "Cette copie de BioForge ne peut pas créer de graphismes {0}x.", "Esta copia de BioForge no puede crear gráficos a {0}x."],
        "This build was made without the art model (README “High-resolution art”). Rooms you haven’t built art for appear enlarged from the original.":
            ["Dieser Build enthält das Grafikmodell nicht (README „High-resolution art“). Räume ohne erstellte Grafik erscheinen als vergrößertes Original.", "Cette version a été compilée sans le modèle graphique (README « High-resolution art »). Les pièces sans graphismes créés apparaissent agrandies depuis l’original.", "Esta versión se compiló sin el modelo de gráficos (README «High-resolution art»). Las salas sin gráficos creados se ven ampliadas a partir del original."],
        "Update the {0}x art?":
            ["{0}x-Grafik aktualisieren?", "Mettre à jour les graphismes {0}x ?", "¿Actualizar los gráficos a {0}x?"],
        "This version of BioForge makes smoother edges and adds monitor art. It rebuilds the {0}x art on this Mac in about 10 minutes; you can keep playing while it builds.":
            ["Diese BioForge-Version macht Kanten glatter und ergänzt Grafik für die Monitore. Sie erstellt die {0}x-Grafik auf diesem Mac in etwa 10 Minuten neu; du kannst währenddessen weiterspielen.", "Cette version de BioForge lisse mieux les contours et ajoute les graphismes des moniteurs. Elle recrée les graphismes {0}x sur ce Mac en environ 10 minutes ; vous pouvez continuer à jouer pendant ce temps.", "Esta versión de BioForge suaviza mejor los bordes y añade gráficos para los monitores. Vuelve a crear los gráficos a {0}x en este Mac en unos 10 minutos; puedes seguir jugando mientras tanto."],
        "Build {0}x art?":
            ["{0}x-Grafik erstellen?", "Créer les graphismes {0}x ?", "¿Crear gráficos a {0}x?"],
        "The art is made on this Mac from your game files. You can keep playing while it builds, and rooms switch to the new art as they’re ready. It takes about 12 minutes on an Apple M4 Pro, longer on older Macs, and about {0} MB of disk space.":
            ["Die Grafik wird auf diesem Mac aus deinen Spieldateien erstellt. Du kannst währenddessen weiterspielen; fertige Räume wechseln sofort zur neuen Grafik. Das dauert auf einem Apple M4 Pro etwa 12 Minuten, auf älteren Macs länger, und braucht etwa {0} MB Speicherplatz.", "Les graphismes sont créés sur ce Mac à partir de vos fichiers de jeu. Vous pouvez continuer à jouer, et les pièces passent aux nouveaux graphismes dès qu’elles sont prêtes. Cela prend environ 12 minutes sur un Apple M4 Pro, plus sur les Mac plus anciens, et environ {0} Mo d’espace disque.", "Los gráficos se crean en este Mac a partir de tus archivos del juego. Puedes seguir jugando, y las salas pasan a los nuevos gráficos en cuanto están listas. Tarda unos 12 minutos en un Apple M4 Pro, más en Mac más antiguos, y ocupa unos {0} MB de disco."],
        "Preparing {0}x Art…":
            ["{0}x-Grafik wird vorbereitet …", "Préparation des graphismes {0}x…", "Preparando gráficos a {0}x…"],
        "Building {0}x Art… {1}%":
            ["{0}x-Grafik wird erstellt … {1} %", "Création des graphismes {0}x… {1} %", "Creando gráficos a {0}x… {1} %"],
        "Preparing {0}x Art":
            ["{0}x-Grafik wird vorbereitet", "Préparation des graphismes {0}x", "Preparando gráficos a {0}x"],
        "Building {0}x Art":
            ["{0}x-Grafik wird erstellt", "Création des graphismes {0}x", "Creando gráficos a {0}x"],
        "Getting the Neural Engine ready for upscaling. This takes about 2 minutes, only the first time.":
            ["Die Neural Engine wird für die Vergrößerung vorbereitet. Das dauert etwa 2 Minuten, nur beim ersten Mal.", "Préparation du Neural Engine pour l’agrandissement. Cela prend environ 2 minutes, uniquement la première fois.", "Preparando el Neural Engine para el escalado. Tarda unos 2 minutos, solo la primera vez."],
        "The art is made on this Mac’s Neural Engine, so the game stays smooth while it builds. Play now and it carries on in the background; rooms switch to the new art as they’re ready.":
            ["Die Grafik entsteht auf der Neural Engine dieses Macs, das Spiel läuft also flüssig weiter. Spiel jetzt, und die Erstellung läuft im Hintergrund weiter; fertige Räume wechseln sofort zur neuen Grafik.", "Les graphismes sont créés par le Neural Engine de ce Mac, le jeu reste donc fluide. Jouez maintenant et la création continue en arrière-plan ; les pièces passent aux nouveaux graphismes dès qu’elles sont prêtes.", "Los gráficos se crean en el Neural Engine de este Mac, así que el juego sigue fluido. Juega ahora y la creación continúa en segundo plano; las salas pasan a los nuevos gráficos en cuanto están listas."],
        "Play Now":
            ["Jetzt spielen", "Jouer maintenant", "Jugar ahora"],
        "Couldn’t build {0}x art.":
            ["Die {0}x-Grafik konnte nicht erstellt werden.", "Impossible de créer les graphismes {0}x.", "No se han podido crear los gráficos a {0}x."],
        "BioForge — Loading…":
            ["BioForge – Wird geladen …", "BioForge — Chargement…", "BioForge — Cargando…"],
        "A new game couldn’t be started.":
            ["Ein neues Spiel konnte nicht gestartet werden.", "Impossible de commencer une nouvelle partie.", "No se ha podido empezar una nueva partida."],
        "The save couldn’t be opened.":
            ["Der Spielstand konnte nicht geöffnet werden.", "Impossible d’ouvrir la sauvegarde.", "No se ha podido abrir la partida guardada."],
        "Choose an autosave to continue from.":
            ["Wähle eine automatische Sicherung, um dort weiterzuspielen.", "Choisissez une sauvegarde auto pour reprendre la partie.", "Elige un autoguardado para continuar desde él."],
        "Choose a save file (.IM1) to open.":
            ["Wähle einen Spielstand (.IM1) zum Öffnen.", "Choisissez une sauvegarde (.IM1) à ouvrir.", "Elige una partida guardada (.IM1) para abrirla."],
        "Open":
            ["Öffnen", "Ouvrir", "Abrir"],
        "BioForge quit unexpectedly last time.":
            ["BioForge wurde beim letzten Mal unerwartet beendet.", "BioForge s’est fermé de manière inattendue la dernière fois.", "BioForge se cerró inesperadamente la última vez."],
        "A bug report can include the crash report, the log and a recording of that game, so it can be replayed.":
            ["Ein Fehlerbericht kann den Absturzbericht, das Protokoll und eine Aufzeichnung dieses Spiels enthalten, damit es sich nachspielen lässt.", "Un rapport de bug peut inclure le rapport de plantage, le journal et un enregistrement de cette partie, pour pouvoir la rejouer.", "Un informe de error puede incluir el informe del fallo, el registro y una grabación de esa partida para poder reproducirla."],
        "Make a Bug Report…":
            ["Fehlerbericht erstellen …", "Créer un rapport de bug…", "Crear un informe de error…"],
        "Report a Bug":
            ["Fehler melden", "Signaler un bug", "Informar de un error"],
        "BioForge will make a zip file with where you are in the game, a recent log, a save of this moment and a recording of your inputs so the problem can be replayed. Nothing is sent anywhere: you attach the file yourself. Say what went wrong (optional):":
            ["BioForge erstellt eine ZIP-Datei mit deiner Position im Spiel, einem aktuellen Protokoll, einem Spielstand von diesem Moment und einer Aufzeichnung deiner Eingaben, damit sich das Problem nachspielen lässt. Es wird nichts verschickt: Du hängst die Datei selbst an. Was ist schiefgelaufen? (optional)", "BioForge va créer un fichier zip avec votre position dans le jeu, un journal récent, une sauvegarde de ce moment et un enregistrement de vos actions pour pouvoir rejouer le problème. Rien n’est envoyé : vous joignez le fichier vous-même. Décrivez ce qui s’est passé (facultatif) :", "BioForge creará un archivo zip con tu posición en el juego, un registro reciente, una partida guardada de este momento y una grabación de tus acciones para poder reproducir el problema. No se envía nada: tú adjuntas el archivo. Cuenta qué ha fallado (opcional):"],
        "What happened?":
            ["Was ist passiert?", "Que s’est-il passé ?", "¿Qué ha pasado?"],
        "Create Report":
            ["Bericht erstellen", "Créer le rapport", "Crear informe"],
        "Cancel":
            ["Abbrechen", "Annuler", "Cancelar"],
        "The report couldn’t be created.":
            ["Der Bericht konnte nicht erstellt werden.", "Impossible de créer le rapport.", "No se ha podido crear el informe."],
        "BioForge is a trademark of Electronic Arts Inc. This is an unofficial fan port; it is not affiliated with, endorsed or sponsored by Electronic Arts, Origin Systems or GOG. It includes no game data: you need your own copy of BioForge. High-Resolution Art uses the HDcube model by Venomalia, included with permission.":
            ["BioForge ist eine Marke von Electronic Arts Inc. Dies ist eine inoffizielle Fan-Portierung; sie steht in keiner Verbindung zu Electronic Arts, Origin Systems oder GOG und wird von ihnen weder unterstützt noch gesponsert. Sie enthält keine Spieldaten: Du brauchst deine eigene Kopie von BioForge. Die hochauflösende Grafik nutzt das HDcube-Modell von Venomalia, mit Genehmigung enthalten.", "BioForge est une marque d’Electronic Arts Inc. Ceci est un portage non officiel réalisé par des fans ; il n’est ni affilié à Electronic Arts, Origin Systems ou GOG, ni approuvé ou sponsorisé par eux. Il ne contient aucune donnée du jeu : vous avez besoin de votre propre copie de BioForge. Les graphismes haute résolution utilisent le modèle HDcube de Venomalia, inclus avec son autorisation.", "BioForge es una marca comercial de Electronic Arts Inc. Este es un port no oficial hecho por fans; no está afiliado a Electronic Arts, Origin Systems ni GOG, ni cuenta con su respaldo o patrocinio. No incluye datos del juego: necesitas tu propia copia de BioForge. Los gráficos de alta resolución usan el modelo HDcube de Venomalia, incluido con permiso."],
        "Controls":
            ["Steuerung", "Commandes", "Controles"],
        "Key":
            ["Taste", "Touche", "Tecla"],
        "Alternate":
            ["Alternative", "Autre touche", "Alternativa"],
        "Controller":
            ["Controller", "Manette", "Mando"],
        "Click a key, then press the new one. Delete clears it; Escape cancels. On a MacBook, Fn with the arrow keys gives Home, End, Page Up and Page Down. In combat, the direction keys attack; hold the kick or punch key with a direction for the other attacks. On a controller, the left stick and directional pad are the directions; on the game's screens they move the pointer, A clicks and B goes back.":
            ["Klicke auf eine Taste und drücke dann die neue. Rückschritt löscht sie, Escape bricht ab. Auf einem MacBook ergeben Fn und die Pfeiltasten Pos1, Ende, Bild auf und Bild ab. Im Kampf greifen die Richtungstasten an; halte die Tritt- oder Schlagtaste zusammen mit einer Richtung für die anderen Angriffe. Am Controller sind der linke Stick und das Steuerkreuz die Richtungen; auf den Bildschirmen des Spiels bewegen sie den Zeiger, A klickt und B geht zurück.", "Cliquez sur une touche, puis appuyez sur la nouvelle. Supprimer l’efface ; Échap annule. Sur un MacBook, Fn avec les flèches donne Début, Fin, Page précédente et Page suivante. En combat, les touches de direction attaquent ; maintenez la touche de coup de pied ou de poing avec une direction pour les autres attaques. Sur une manette, le stick gauche et la croix directionnelle sont les directions ; sur les écrans du jeu, ils déplacent le pointeur, A clique et B revient en arrière.", "Haz clic en una tecla y pulsa la nueva. Eliminar la borra; Esc cancela. En un MacBook, Fn con las flechas da Inicio, Fin, Re Pág y Av Pág. En combate, las teclas de dirección atacan; mantén la tecla de patada o de puñetazo con una dirección para los demás ataques. En un mando, el stick izquierdo y la cruceta son las direcciones; en las pantallas del juego mueven el puntero, A hace clic y B vuelve atrás."],
        "Restore Defaults":
            ["Standard wiederherstellen", "Rétablir les réglages par défaut", "Restaurar valores por omisión"],
        "Press a Button…":
            ["Taste am Controller drücken …", "Appuyez sur un bouton…", "Pulsa un botón…"],
        "Press a Key…":
            ["Taste drücken …", "Appuyez sur une touche…", "Pulsa una tecla…"],
        "Stick / D-pad":
            ["Stick / Steuerkreuz", "Stick / croix", "Stick / cruceta"],
        "None":
            ["Keine", "Aucune", "Ninguna"],
        "Key {0}":
            ["Taste {0}", "Touche {0}", "Tecla {0}"],
        "This app plays the 1995 game BioForge from your own copy of the game. It does not include the game’s files.":
            ["Diese App spielt das Spiel BioForge von 1995 mit deiner eigenen Kopie des Spiels. Die Spieldateien sind nicht enthalten.", "Cette app fait tourner le jeu BioForge de 1995 à partir de votre propre copie du jeu. Elle ne contient pas les fichiers du jeu.", "Esta app ejecuta el juego BioForge de 1995 a partir de tu propia copia del juego. No incluye los archivos del juego."],
        "Getting started":
            ["Erste Schritte", "Pour commencer", "Primeros pasos"],
        "Choose File > Open Game Folder… and pick the folder that contains BIOFORGE.EXE and a ROOMS folder. In a GOG installation that is the Bioforge folder inside the app folder; picking a folder above it also works. The app remembers the folder.":
            ["Wähle „Ablage > Spielordner öffnen …“ und dann den Ordner mit BIOFORGE.EXE und einem Ordner ROOMS. Bei einer GOG-Installation ist das der Ordner Bioforge im Ordner app; ein Ordner darüber funktioniert auch. Die App merkt sich den Ordner.", "Choisissez Fichier > Ouvrir le dossier du jeu…, puis le dossier qui contient BIOFORGE.EXE et un dossier ROOMS. Dans une installation GOG, c’est le dossier Bioforge dans le dossier app ; un dossier au-dessus fonctionne aussi. L’app se souvient du dossier.", "Elige Archivo > Abrir carpeta del juego… y luego la carpeta que contiene BIOFORGE.EXE y una carpeta ROOMS. En una instalación de GOG es la carpeta Bioforge dentro de la carpeta app; una carpeta superior también sirve. La app recuerda la carpeta."],
        "Choose Game > New Game (⌘N) to start from the beginning.":
            ["Wähle „Spiel > Neues Spiel“ (⌘N), um von vorn zu beginnen.", "Choisissez Jeu > Nouvelle partie (⌘N) pour commencer depuis le début.", "Elige Juego > Nueva partida (⌘N) para empezar desde el principio."],
        "These are your current keys. To change them, choose BioForge > Settings… (⌘,).":
            ["Das sind deine aktuellen Tasten. Ändern kannst du sie unter „BioForge > Einstellungen …“ (⌘,).", "Voici vos touches actuelles. Pour les modifier, choisissez BioForge > Réglages… (⌘,).", "Estas son tus teclas actuales. Para cambiarlas, elige BioForge > Ajustes… (⌘,)."],
        "Not set":
            ["Nicht belegt", "Non attribuée", "Sin asignar"],
        " or ":
            [" oder ", " ou ", " o "],
        "Escape pauses the game by opening the options dialog, closes the game’s screens and monitors, and skips the intro and the scenes the original lets you skip.":
            ["Escape hält das Spiel an, indem es den Optionsdialog öffnet, schließt die Bildschirme und Monitore des Spiels und überspringt das Intro und die Szenen, die auch das Original überspringen lässt.", "Échap met le jeu en pause en ouvrant la fenêtre d’options, ferme les écrans et moniteurs du jeu, et passe l’intro et les scènes que l’original permet de passer.", "Esc pausa el juego abriendo el diálogo de opciones, cierra las pantallas y monitores del juego, y salta la introducción y las escenas que el original permite saltar."],
        "Game controllers":
            ["Controller", "Manettes", "Mandos"],
        "Connect a controller in System Settings > Bluetooth or by cable; BioForge finds it by itself, and the keyboard keeps working. The left stick and directional pad are the eight directions. On the game’s screens they move the pointer, A clicks and B goes back. To change the buttons, choose BioForge > Settings… (⌘,).":
            ["Verbinde einen Controller unter „Systemeinstellungen > Bluetooth“ oder per Kabel; BioForge erkennt ihn selbst, und die Tastatur funktioniert weiter. Der linke Stick und das Steuerkreuz sind die acht Richtungen. Auf den Bildschirmen des Spiels bewegen sie den Zeiger, A klickt und B geht zurück. Die Tasten änderst du unter „BioForge > Einstellungen …“ (⌘,).", "Connectez une manette dans Réglages Système > Bluetooth ou par câble ; BioForge la détecte tout seul, et le clavier continue de fonctionner. Le stick gauche et la croix directionnelle sont les huit directions. Sur les écrans du jeu, ils déplacent le pointeur, A clique et B revient en arrière. Pour modifier les boutons, choisissez BioForge > Réglages… (⌘,).", "Conecta un mando en Ajustes del Sistema > Bluetooth o por cable; BioForge lo detecta solo y el teclado sigue funcionando. El stick izquierdo y la cruceta son las ocho direcciones. En las pantallas del juego mueven el puntero, A hace clic y B vuelve atrás. Para cambiar los botones, elige BioForge > Ajustes… (⌘,)."],
        "Fighting":
            ["Kämpfen", "Combat", "Combate"],
        "Press the Combat Mode key to raise your fists. In combat mode the movement keys become attacks: hold the Kicks or Punches key with a direction for other attacks. Lex turns to face an enemy who is close. With a gun in hand, Shoot fires it.":
            ["Drücke die Taste für den Kampfmodus, um die Fäuste zu heben. Im Kampfmodus werden die Bewegungstasten zu Angriffen: Halte die Taste für Tritte oder Schläge zusammen mit einer Richtung für weitere Angriffe. Lex dreht sich zu einem nahen Gegner. Mit einer Waffe in der Hand feuert „Schießen“ sie ab.", "Appuyez sur la touche du mode combat pour lever les poings. En mode combat, les touches de déplacement deviennent des attaques : maintenez la touche Coups de pied ou Coups de poing avec une direction pour d’autres attaques. Lex se tourne vers un ennemi proche. Avec une arme en main, Tirer fait feu.", "Pulsa la tecla del modo de combate para levantar los puños. En modo de combate, las teclas de movimiento se convierten en ataques: mantén la tecla de Patadas o Puñetazos con una dirección para otros ataques. Lex se gira hacia un enemigo cercano. Con un arma en la mano, Disparar la usa."],
        "To heal, open Diagnostics and switch on repair; it uses your battery. Medical kits from the inventory heal too.":
            ["Zum Heilen öffne die Diagnose und schalte die Reparatur ein; sie verbraucht deine Batterie. Medikits aus dem Inventar heilen auch.", "Pour vous soigner, ouvrez le Diagnostic et activez la réparation ; elle utilise votre batterie. Les trousses médicales de l’inventaire soignent aussi.", "Para curarte, abre el Diagnóstico y activa la reparación; usa tu batería. Los botiquines del inventario también curan."],
        "Saving and loading":
            ["Speichern und Laden", "Sauvegarder et charger", "Guardar y cargar"],
        "Save and Load open the game’s own options dialog, with nine slots. Saves are kept in ~/Library/Application Support/BioForge/Saves and use the original game’s file format, so they can be copied to and from the DOS game. BioForge also autosaves when you enter a new level (the newest five are kept); File > Open Autosave… continues from one.":
            ["Speichern und Laden öffnen den Optionsdialog des Spiels mit neun Plätzen. Spielstände liegen in ~/Library/Application Support/BioForge/Saves und haben das Dateiformat des Originals, lassen sich also mit dem DOS-Spiel austauschen. BioForge sichert außerdem automatisch, wenn du ein neues Level betrittst (die neuesten fünf bleiben erhalten); mit „Ablage > Automatische Sicherung öffnen …“ spielst du dort weiter.", "Sauvegarder et Charger ouvrent la fenêtre d’options du jeu, avec neuf emplacements. Les sauvegardes sont dans ~/Library/Application Support/BioForge/Saves et utilisent le format de fichier du jeu d’origine : elles peuvent être échangées avec le jeu DOS. BioForge sauvegarde aussi automatiquement à l’entrée de chaque nouveau niveau (les cinq plus récentes sont conservées) ; Fichier > Ouvrir une sauvegarde auto… reprend depuis l’une d’elles.", "Guardar y Cargar abren el diálogo de opciones del propio juego, con nueve ranuras. Las partidas se guardan en ~/Library/Application Support/BioForge/Saves y usan el formato de archivo del juego original, así que se pueden intercambiar con el juego de DOS. BioForge también guarda automáticamente al entrar en un nivel nuevo (se conservan las cinco más recientes); Archivo > Abrir autoguardado… continúa desde una de ellas."],
        "Sound and picture":
            ["Ton und Bild", "Son et image", "Sonido e imagen"],
        "Game > Mute (⌥⌘M) silences everything. Game > Music Device chooses General MIDI or the original AdLib music. Game > Language switches the voices and text between English, Deutsch and Français; Español shows BioForge’s own menus and windows in Spanish, with the game in English. View > Correct Aspect Ratio shows the picture at the shape of a 1995 monitor; Enter Full Screen is ⌃⌘F. The game pauses while the app is in the background.":
            ["„Spiel > Ton aus“ (⌥⌘M) schaltet alles stumm. „Spiel > Musikgerät“ wählt General MIDI oder die originale AdLib-Musik. „Spiel > Sprache“ schaltet Stimmen und Texte zwischen English, Deutsch und Français um; Español zeigt die Menüs und Fenster von BioForge auf Spanisch, das Spiel bleibt Englisch. „Darstellung > Seitenverhältnis korrigieren“ zeigt das Bild im Format eines Monitors von 1995; der Vollbildmodus ist ⌃⌘F. Das Spiel pausiert, während die App im Hintergrund ist.", "Jeu > Couper le son (⌥⌘M) coupe tout. Jeu > Périphérique musical choisit General MIDI ou la musique AdLib d’origine. Jeu > Langue fait passer les voix et les textes entre English, Deutsch et Français ; Español affiche les menus et fenêtres de BioForge en espagnol, avec le jeu en anglais. Présentation > Corriger le format d’image affiche l’image aux proportions d’un moniteur de 1995 ; le plein écran est ⌃⌘F. Le jeu se met en pause quand l’app est en arrière-plan.", "Juego > Silenciar (⌥⌘M) lo silencia todo. Juego > Dispositivo de música elige General MIDI o la música AdLib original. Juego > Idioma cambia las voces y los textos entre English, Deutsch y Français; Español muestra los menús y ventanas de BioForge en español, con el juego en inglés. Visualización > Corregir relación de aspecto muestra la imagen con la forma de un monitor de 1995; la pantalla completa es ⌃⌘F. El juego se pausa mientras la app está en segundo plano."],
        "View > High-Resolution Art draws the picture at twice or four times the original resolution: choose 2x or 4x. The art is generated on this Mac from your game files by an AI-guided filter that keeps the game’s own colours; it isn’t hand-drawn. The first time, it builds in the background while you play, and rooms switch to the new art as they’re ready. Movies and monitors appear as in 1995.":
            ["„Darstellung > Hochauflösende Grafik“ zeichnet das Bild in doppelter oder vierfacher Auflösung: Wähle 2x oder 4x. Die Grafik wird auf diesem Mac aus deinen Spieldateien von einem KI-gestützten Filter erzeugt, der die Farben des Spiels beibehält; sie ist nicht von Hand gezeichnet. Beim ersten Mal entsteht sie im Hintergrund, während du spielst, und fertige Räume wechseln sofort zur neuen Grafik. Filme und Monitore erscheinen wie 1995.", "Présentation > Graphismes haute résolution affiche l’image à deux ou quatre fois la résolution d’origine : choisissez 2x ou 4x. Les graphismes sont générés sur ce Mac à partir de vos fichiers de jeu par un filtre guidé par IA qui garde les couleurs du jeu ; ils ne sont pas dessinés à la main. La première fois, ils sont créés en arrière-plan pendant que vous jouez, et les pièces passent aux nouveaux graphismes dès qu’elles sont prêtes. Les films et les moniteurs s’affichent comme en 1995.", "Visualización > Gráficos de alta resolución dibuja la imagen al doble o al cuádruple de la resolución original: elige 2x o 4x. Los gráficos se generan en este Mac a partir de tus archivos del juego con un filtro guiado por IA que conserva los colores del juego; no están dibujados a mano. La primera vez se crean en segundo plano mientras juegas, y las salas pasan a los nuevos gráficos en cuanto están listas. Las películas y los monitores se ven como en 1995."],
        "If something goes wrong":
            ["Wenn etwas schiefgeht", "En cas de problème", "Si algo falla"],
        "To report a bug, choose Help > Report a Bug… at the moment it happens. BioForge makes a zip file with where you are, a recent log and a save of that moment, and shows it in the Finder. Nothing is sent anywhere: attach the file yourself. After a crash, open BioForge again: it offers to make a report, which includes the crash report, the end of the last session’s log and a recording of that game.":
            ["Um einen Fehler zu melden, wähle „Hilfe > Fehler melden …“ genau dann, wenn er auftritt. BioForge erstellt eine ZIP-Datei mit deiner Position, einem aktuellen Protokoll und einem Spielstand von diesem Moment und zeigt sie im Finder. Es wird nichts verschickt: Hänge die Datei selbst an. Öffne BioForge nach einem Absturz erneut: Es bietet einen Bericht an, der den Absturzbericht, das Ende des letzten Protokolls und eine Aufzeichnung dieses Spiels enthält.", "Pour signaler un bug, choisissez Aide > Signaler un bug… au moment où il se produit. BioForge crée un fichier zip avec votre position, un journal récent et une sauvegarde de ce moment, et l’affiche dans le Finder. Rien n’est envoyé : joignez le fichier vous-même. Après un plantage, rouvrez BioForge : il propose de créer un rapport, avec le rapport de plantage, la fin du journal de la dernière session et un enregistrement de cette partie.", "Para informar de un error, elige Ayuda > Informar de un error… en el momento en que ocurra. BioForge crea un archivo zip con tu posición, un registro reciente y una partida guardada de ese momento, y lo muestra en el Finder. No se envía nada: adjunta tú el archivo. Tras un fallo, vuelve a abrir BioForge: te ofrecerá crear un informe con el informe del fallo, el final del registro de la última sesión y una grabación de esa partida."],
        "If the app says the folder isn’t a BioForge game folder, choose the folder that contains BIOFORGE.EXE. This is a beta: some things still differ from the original game.":
            ["Wenn die App meldet, dass der Ordner kein BioForge-Spielordner ist, wähle den Ordner mit BIOFORGE.EXE. Dies ist eine Beta: Manches weicht noch vom Originalspiel ab.", "Si l’app indique que le dossier n’est pas un dossier de jeu BioForge, choisissez le dossier qui contient BIOFORGE.EXE. Ceci est une bêta : certaines choses diffèrent encore du jeu d’origine.", "Si la app dice que la carpeta no es una carpeta del juego BioForge, elige la carpeta que contiene BIOFORGE.EXE. Esto es una beta: algunas cosas todavía difieren del juego original."],
        "BioForge is a trademark of Electronic Arts Inc. This is an unofficial fan port; it is not affiliated with, endorsed or sponsored by Electronic Arts, Origin Systems or GOG. It includes no game data: you need your own copy of BioForge.":
            ["BioForge ist eine Marke von Electronic Arts Inc. Dies ist eine inoffizielle Fan-Portierung; sie steht in keiner Verbindung zu Electronic Arts, Origin Systems oder GOG und wird von ihnen weder unterstützt noch gesponsert. Sie enthält keine Spieldaten: Du brauchst deine eigene Kopie von BioForge.", "BioForge est une marque d’Electronic Arts Inc. Ceci est un portage non officiel réalisé par des fans ; il n’est ni affilié à Electronic Arts, Origin Systems ou GOG, ni approuvé ou sponsorisé par eux. Il ne contient aucune donnée du jeu : vous avez besoin de votre propre copie de BioForge.", "BioForge es una marca comercial de Electronic Arts Inc. Este es un port no oficial hecho por fans; no está afiliado a Electronic Arts, Origin Systems ni GOG, ni cuenta con su respaldo o patrocinio. No incluye datos del juego: necesitas tu propia copia de BioForge."],
        " and {0} more":
            [" und {0} weitere", " et {0} autres", " y {0} más"],
        "The game data in “{0}” is incomplete: {1} is missing. Choose another folder.":
            ["Die Spieldaten in „{0}“ sind unvollständig: {1} fehlt. Wähle einen anderen Ordner.", "Les données du jeu dans « {0} » sont incomplètes : il manque {1}. Choisissez un autre dossier.", "Los datos del juego en «{0}» están incompletos: falta {1}. Elige otra carpeta."],
        "The game data in “{0}” is incomplete: {1} are missing. Choose another folder.":
            ["Die Spieldaten in „{0}“ sind unvollständig: {1} fehlen. Wähle einen anderen Ordner.", "Les données du jeu dans « {0} » sont incomplètes : il manque {1}. Choisissez un autre dossier.", "Los datos del juego en «{0}» están incompletos: faltan {1}. Elige otra carpeta."],
        "The game data is incomplete.":
            ["Die Spieldaten sind unvollständig.", "Les données du jeu sont incomplètes.", "Los datos del juego están incompletos."],
        "Missing from “{0}”: {1}.":
            ["In „{0}“ fehlt: {1}.", "Manquant dans « {0} » : {1}.", "Falta en «{0}»: {1}."],
        "Reinstall the game or choose another folder.":
            ["Installiere das Spiel neu oder wähle einen anderen Ordner.", "Réinstallez le jeu ou choisissez un autre dossier.", "Vuelve a instalar el juego o elige otra carpeta."],
        "The game files differ from the tested release.":
            ["Die Spieldateien weichen von der getesteten Version ab.", "Les fichiers du jeu diffèrent de la version testée.", "Los archivos del juego son distintos de la versión probada."],
        "These files aren’t the ones in the GOG release 2.1.0.14 BioForge was tested with: {0}. The game may still work. Help > Report a Bug lists them.":
            ["Diese Dateien stimmen nicht mit der GOG-Version 2.1.0.14 überein, mit der BioForge getestet wurde: {0}. Das Spiel funktioniert vielleicht trotzdem. „Hilfe > Fehler melden“ führt sie auf.", "Ces fichiers ne sont pas ceux de la version GOG 2.1.0.14 avec laquelle BioForge a été testé : {0}. Le jeu peut quand même fonctionner. Aide > Signaler un bug les liste.", "Estos archivos no son los de la versión de GOG 2.1.0.14 con la que se probó BioForge: {0}. Puede que el juego funcione igualmente. Ayuda > Informar de un error los incluye."],
        "The game folder used last time can’t be found: {0}. If you moved it, choose it again.":
            ["Der zuletzt verwendete Spielordner wurde nicht gefunden: {0}. Falls du ihn verschoben hast, wähle ihn erneut.", "Le dossier de jeu utilisé la dernière fois est introuvable : {0}. Si vous l’avez déplacé, choisissez-le à nouveau.", "No se encuentra la carpeta del juego usada la última vez: {0}. Si la has movido, vuelve a elegirla."],
        "“{0}” isn’t a BioForge game folder.":
            ["„{0}“ ist kein BioForge-Spielordner.", "« {0} » n’est pas un dossier de jeu BioForge.", "«{0}» no es una carpeta del juego BioForge."],
        "Choose the folder that contains BIOFORGE.EXE and a ROOMS folder. In a GOG installation it’s the Bioforge folder inside the app folder.":
            ["Wähle den Ordner mit BIOFORGE.EXE und einem Ordner ROOMS. Bei einer GOG-Installation ist das der Ordner Bioforge im Ordner app.", "Choisissez le dossier qui contient BIOFORGE.EXE et un dossier ROOMS. Dans une installation GOG, c’est le dossier Bioforge dans le dossier app.", "Elige la carpeta que contiene BIOFORGE.EXE y una carpeta ROOMS. En una instalación de GOG es la carpeta Bioforge dentro de la carpeta app."],
        "The game data in “{0}” couldn’t be read. Make sure the installation is complete, or choose another folder.":
            ["Die Spieldaten in „{0}“ konnten nicht gelesen werden. Prüfe, ob die Installation vollständig ist, oder wähle einen anderen Ordner.", "Impossible de lire les données du jeu dans « {0} ». Vérifiez que l’installation est complète, ou choisissez un autre dossier.", "No se han podido leer los datos del juego en «{0}». Comprueba que la instalación esté completa o elige otra carpeta."],
        "BioForge couldn’t read the game data.":
            ["BioForge konnte die Spieldaten nicht lesen.", "BioForge n’a pas pu lire les données du jeu.", "BioForge no ha podido leer los datos del juego."],
        "Folder: {0}":
            ["Ordner: {0}", "Dossier : {0}", "Carpeta: {0}"],
        "The saved game couldn’t be loaded.":
            ["Der Spielstand konnte nicht geladen werden.", "Impossible de charger la sauvegarde.", "No se ha podido cargar la partida guardada."],
        "Slot {0}: {1}":
            ["Platz {0}: {1}", "Emplacement {0} : {1}", "Ranura {0}: {1}"],
        "The game couldn’t be saved.":
            ["Das Spiel konnte nicht gespeichert werden.", "Impossible de sauvegarder la partie.", "No se ha podido guardar la partida."],
        "Any earlier save in that slot is unchanged.":
            ["Ein früherer Spielstand auf diesem Platz bleibt unverändert.", "Une sauvegarde précédente dans cet emplacement reste intacte.", "Si había una partida anterior en esa ranura, no ha cambiado."],
        "That key can’t be used.":
            ["Diese Taste geht nicht.", "Cette touche est réservée.", "Esa tecla no se puede usar."],
        "Square Pixels":
            ["Quadratische Pixel", "Pixels carrés", "Píxeles cuadrados"],
        ", building":
            [", wird erstellt", ", en cours", ", creándose"],
        "Reset to Defaults":
            ["Standard wiederherstellen", "Réglages par défaut", "Restaurar valores"],
        "Back":
            ["Zurück", "Retour", "Atrás"],
        "Press a key for {0} - Escape cancels":
            ["{0}: Taste drücken - Esc bricht ab", "Touche pour {0} - Échap annule", "Tecla para {0} - Esc cancela"],
        "Press a button for {0} - D-pad cancels":
            ["{0}: Taste drücken - D-Pad bricht ab", "Bouton pour {0} - croix annule", "Botón para {0} - cruceta cancela"],
        "D-pad: choose   A: select   B: back":
            ["Steuerkreuz: wählen   A: OK   B: zurück", "Croix : choisir   A : valider   B : retour", "Cruceta: elegir   A: aceptar   B: atrás"],
        "Arrows: choose and change   Enter: select   Esc: back":
            ["Pfeile: wählen und ändern   Enter: OK   Esc: zurück", "Flèches : choisir   Entrée : valider   Échap : retour", "Flechas: elegir y cambiar   Intro: aceptar   Esc: atrás"],
        "Settings":
            ["Einstellungen", "Réglages", "Ajustes"],
        "Keyboard Controls":
            ["Tastaturbelegung", "Commandes du clavier", "Controles del teclado"],
        "Full Screen":
            ["Vollbild", "Plein écran", "Pantalla completa"],
        "Aspect Ratio":
            ["Seitenverhältnis", "Format d'image", "Relación de aspecto"],
        "Music":
            ["Musik", "Musique", "Música"],
        "Controller…":
            ["Controller …", "Manette…", "Mando…"],
        "Done":
            ["Fertig", "Terminé", "Listo"],
        "No SoundFont (.sf2) found: AdLib plays. See the log.":
            ["Kein SoundFont (.sf2) gefunden: AdLib spielt. Siehe Protokoll.", "Aucune SoundFont (.sf2) : AdLib joue. Voir le journal.", "No hay SoundFont (.sf2): suena AdLib. Mira el registro."],
        "Preparing {0}x art. Return stops.":
            ["{0}x-Grafik wird vorbereitet. Eingabe stoppt.", "Préparation des graphismes {0}x. Entrée arrête.", "Preparando gráficos a {0}x. Intro detiene."],
        "Building {0}x art: {1}%. Return stops.":
            ["{0}x-Grafik wird erstellt: {1} %. Eingabe stoppt.", "Création des graphismes {0}x : {1} %. Entrée arrête.", "Creando gráficos a {0}x: {1} %. Intro detiene."],
        "Building {0}x Art {1}%":
            ["{0}x-Grafik wird erstellt {1} %", "Création des graphismes {0}x {1} %", "Creando gráficos a {0}x {1} %"],
        "BioForge can repaint the rooms and characters at 2x or 4x on this PC from your game files, keeping the original pixel-art look. It runs on the graphics card and takes about {0} minutes on a GeForce GTX 1070 from 2016 (newer cards are faster), and about 115 MB (2x) or 300 MB (4x). You can play while it builds; rooms switch to the new art as they’re ready. You can also do this later: F1, High-Resolution Art.":
            ["BioForge kann Räume und Figuren auf diesem PC aus deinen Spieldateien in 2x oder 4x neu zeichnen, im Pixel-Art-Stil des Originals. Das läuft auf der Grafikkarte und dauert auf einer GeForce GTX 1070 von 2016 etwa {0} Minuten (neuere Karten sind schneller); es braucht etwa 115 MB (2x) oder 300 MB (4x). Du kannst währenddessen spielen; fertige Räume wechseln sofort zur neuen Grafik. Du kannst das auch später tun: F1, Hochauflösende Grafik.", "BioForge peut redessiner les pièces et les personnages en 2x ou 4x sur ce PC à partir de vos fichiers de jeu, en gardant l’aspect pixel art d’origine. Cela utilise la carte graphique et prend environ {0} minutes sur une GeForce GTX 1070 de 2016 (les cartes plus récentes sont plus rapides), et environ 115 Mo (2x) ou 300 Mo (4x). Vous pouvez jouer pendant la création ; les pièces passent aux nouveaux graphismes dès qu’elles sont prêtes. Vous pouvez aussi le faire plus tard : F1, Graphismes haute résolution.", "BioForge puede redibujar las salas y los personajes a 2x o 4x en este PC a partir de tus archivos del juego, conservando el aspecto pixel art original. Usa la tarjeta gráfica y tarda unos {0} minutos en una GeForce GTX 1070 de 2016 (las tarjetas más nuevas son más rápidas), y ocupa unos 115 MB (2x) o 300 MB (4x). Puedes jugar mientras se crea; las salas pasan a los nuevos gráficos en cuanto están listas. También puedes hacerlo más tarde: F1, Gráficos de alta resolución."],
        "This version of BioForge makes smoother edges and adds monitor art. It rebuilds the {0}x art on this PC; you can keep playing while it builds.":
            ["Diese BioForge-Version macht Kanten glatter und ergänzt Grafik für die Monitore. Sie erstellt die {0}x-Grafik auf diesem PC neu; du kannst währenddessen weiterspielen.", "Cette version de BioForge lisse mieux les contours et ajoute les graphismes des moniteurs. Elle recrée les graphismes {0}x sur ce PC ; vous pouvez continuer à jouer pendant ce temps.", "Esta versión de BioForge suaviza mejor los bordes y añade gráficos para los monitores. Vuelve a crear los gráficos a {0}x en este PC; puedes seguir jugando mientras tanto."],
        "The art is made on this PC’s graphics card from your game files. You can keep playing while it builds, and rooms switch to the new art as they’re ready. It takes about {0} minutes on a GeForce GTX 1070 from 2016 (newer cards are faster), and about {1} MB of disk space.":
            ["Die Grafik wird auf der Grafikkarte dieses PCs aus deinen Spieldateien erstellt. Du kannst währenddessen weiterspielen; fertige Räume wechseln sofort zur neuen Grafik. Das dauert auf einer GeForce GTX 1070 von 2016 etwa {0} Minuten (neuere Karten sind schneller) und braucht etwa {1} MB Speicherplatz.", "Les graphismes sont créés par la carte graphique de ce PC à partir de vos fichiers de jeu. Vous pouvez continuer à jouer, et les pièces passent aux nouveaux graphismes dès qu’elles sont prêtes. Cela prend environ {0} minutes sur une GeForce GTX 1070 de 2016 (les cartes plus récentes sont plus rapides), et environ {1} Mo d’espace disque.", "Los gráficos se crean en la tarjeta gráfica de este PC a partir de tus archivos del juego. Puedes seguir jugando, y las salas pasan a los nuevos gráficos en cuanto están listas. Tarda unos {0} minutos en una GeForce GTX 1070 de 2016 (las tarjetas más nuevas son más rápidas) y ocupa unos {1} MB de disco."],
        "The {0}x art couldn’t be built.":
            ["Die {0}x-Grafik konnte nicht erstellt werden.", "Impossible de créer les graphismes {0}x.", "No se han podido crear los gráficos a {0}x."],
        "This PC’s graphics card can’t build it: it needs a DirectX 12 graphics card with current drivers. The game plays on with the original art.":
            ["Die Grafikkarte dieses PCs kann sie nicht erstellen: Dafür ist eine DirectX-12-Grafikkarte mit aktuellen Treibern nötig. Das Spiel läuft mit der Originalgrafik weiter.", "La carte graphique de ce PC ne peut pas les créer : il faut une carte graphique DirectX 12 avec des pilotes à jour. Le jeu continue avec les graphismes d’origine.", "La tarjeta gráfica de este PC no puede crearlos: hace falta una tarjeta gráfica con DirectX 12 y controladores actualizados. El juego sigue con los gráficos originales."],
        "BioForge needs your own copy of the game. Choose the folder that contains BIOFORGE.EXE and a ROOMS folder. In a GOG installation it’s the Bioforge folder inside the app folder.":
            ["BioForge braucht deine eigene Kopie des Spiels. Wähle den Ordner mit BIOFORGE.EXE und einem Ordner ROOMS. Bei einer GOG-Installation ist das der Ordner Bioforge im Ordner app.", "BioForge a besoin de votre propre copie du jeu. Choisissez le dossier qui contient BIOFORGE.EXE et un dossier ROOMS. Dans une installation GOG, c’est le dossier Bioforge dans le dossier app.", "BioForge necesita tu propia copia del juego. Elige la carpeta que contiene BIOFORGE.EXE y una carpeta ROOMS. En una instalación de GOG es la carpeta Bioforge dentro de la carpeta app."],
        "Choose Folder…":
            ["Ordner wählen …", "Choisir le dossier…", "Elegir carpeta…"],
        "Quit":
            ["Beenden", "Quitter", "Salir"],
        "Cross":
            ["Kreuz", "Croix", "Cruz"],
        "Circle":
            ["Kreis", "Rond", "Círculo"],
        "Square":
            ["Quadrat", "Carré", "Cuadrado"],
        "Triangle":
            ["Dreieck", "Triangle", "Triángulo"],
        "Movement":
            ["Bewegung", "Déplacement", "Movimiento"],
        "Walk Forward / Attack 8":
            ["Vorwärts / Angriff 8", "Avancer / Attaque 8", "Avanzar / Ataque 8"],
        "Walk Back / Attack 2":
            ["Rückwärts / Angriff 2", "Reculer / Attaque 2", "Retroceder / Ataque 2"],
        "Turn Left / Attack 4":
            ["Links drehen / Angriff 4", "Tourner à gauche / Attaque 4", "Girar a la izquierda / Ataque 4"],
        "Turn Right / Attack 6":
            ["Rechts drehen / Angriff 6", "Tourner à droite / Attaque 6", "Girar a la derecha / Ataque 6"],
        "Walk Forward (Home) / Attack 7":
            ["Vorwärts (Pos1) / Angriff 7", "Avancer (Début) / Attaque 7", "Avanzar (Inicio) / Ataque 7"],
        "Walk Forward (Page Up) / Attack 9":
            ["Vorwärts (Bild auf) / Angriff 9", "Avancer (Page préc.) / Attaque 9", "Avanzar (Re Pág) / Ataque 9"],
        "Sidestep Left / Attack 1":
            ["Seitschritt links / Angriff 1", "Pas à gauche / Attaque 1", "Paso a la izquierda / Ataque 1"],
        "Sidestep Right / Attack 3":
            ["Seitschritt rechts / Angriff 3", "Pas à droite / Attaque 3", "Paso a la derecha / Ataque 3"],
        "Run (Shift)":
            ["Rennen (Umschalt)", "Courir (Maj)", "Correr (Mayús)"],
        "Combat":
            ["Kampf", "Combat", "Combate"],
        "Combat Mode On/Off":
            ["Kampfmodus an/aus", "Mode combat oui/non", "Modo de combate sí/no"],
        "Kicks: Hold with a Direction (Ctrl)":
            ["Tritte (Strg + Richtung)", "Coups de pied (Ctrl + direction)", "Patadas (Ctrl + dirección)"],
        "Punches: Hold with a Direction (Alt)":
            ["Schläge (Alt + Richtung)", "Coups de poing (Alt + direction)", "Puñetazos (Alt + dirección)"],
        "Shoot (Keypad 5)":
            ["Schießen (Ziffernblock 5)", "Tirer (pavé num. 5)", "Disparar (teclado num. 5)"],
        "Items":
            ["Gegenstände", "Objets", "Objetos"],
        "Use":
            ["Benutzen", "Utiliser", "Usar"],
        "Pick Up / Put Down":
            ["Aufheben / Ablegen", "Ramasser / Poser", "Coger / Dejar"],
        "Monitor":
            ["Monitor", "Moniteur", "Monitor"],
        "Personal Monitor":
            ["Persönlicher Monitor", "Moniteur personnel", "Monitor personal"],
        "Inventory":
            ["Inventar", "Inventaire", "Inventario"],
        "Diagnostics":
            ["Diagnose", "Diagnostic", "Diagnóstico"],
        "Journal":
            ["Tagebuch", "Journal", "Diario"],
        "Options":
            ["Optionen", "Options", "Opciones"],
        "Save":
            ["Speichern", "Sauvegarder", "Guardar"],
        "Load":
            ["Laden", "Charger", "Cargar"],
        "Credits":
            ["Mitwirkende", "Crédits", "Créditos"],
        "Exit (with Alt)":
            ["Beenden (mit Alt)", "Quitter (avec Alt)", "Salir (con Alt)"],
        "Version (with Alt)":
            ["Version (mit Alt)", "Version (avec Alt)", "Versión (con Alt)"],
        "Darker (with Shift or Alt)":
            ["Dunkler (mit Umschalt oder Alt)", "Plus sombre (avec Maj ou Alt)", "Más oscuro (con Mayús o Alt)"],
        "Brighter (with Shift or Alt)":
            ["Heller (mit Umschalt oder Alt)", "Plus clair (avec Maj ou Alt)", "Más claro (con Mayús o Alt)"],
        "Left Shoulder":
            ["Linke Schultertaste", "Gâchette haute gauche", "Botón superior izq."],
        "Right Shoulder":
            ["Rechte Schultertaste", "Gâchette haute droite", "Botón superior dcho."],
        "Left Trigger":
            ["Linker Trigger", "Gâchette gauche", "Gatillo izquierdo"],
        "Right Trigger":
            ["Rechter Trigger", "Gâchette droite", "Gatillo derecho"],
        "Left Stick Press":
            ["Linken Stick drücken", "Clic stick gauche", "Pulsar stick izquierdo"],
        "Right Stick Press":
            ["Rechten Stick drücken", "Clic stick droit", "Pulsar stick derecho"],
        "Menu":
            ["Menü", "Menu", "Menú"],
        "Keypad {0}":
            ["Ziffernblock {0}", "Pavé num. {0}", "Teclado num. {0}"],
        "Keypad Enter":
            ["Ziffernblock Enter", "Pavé num. Entrée", "Teclado num. Intro"],
        "Home (fn ←)":
            ["Pos1 (fn ←)", "Début (fn ←)", "Inicio (fn ←)"],
        "End (fn →)":
            ["Ende (fn →)", "Fin (fn →)", "Fin (fn →)"],
        "Page Up (fn ↑)":
            ["Bild auf (fn ↑)", "Page préc. (fn ↑)", "Re Pág (fn ↑)"],
        "Page Down (fn ↓)":
            ["Bild ab (fn ↓)", "Page suiv. (fn ↓)", "Av Pág (fn ↓)"],
        "Space":
            ["Leertaste", "Espace", "Espacio"],
        "Return":
            ["Eingabe", "Entrée", "Intro"],
        "Tab":
            ["Tab", "Tab", "Tabulador"],
        "Delete":
            ["Rückschritt", "Supprimer", "Eliminar"],
        "Forward Delete":
            ["Entf", "Suppr.", "Suprimir"],
        "Left Shift":
            ["Umschalt links", "Maj gauche", "Mayús izq."],
        "Right Shift":
            ["Umschalt rechts", "Maj droite", "Mayús dcha."],
        "Left Control":
            ["Control links", "Contrôle gauche", "Control izq."],
        "Right Control":
            ["Control rechts", "Contrôle droite", "Control dcha."],
        "Left Option":
            ["Wahltaste links", "Option gauche", "Opción izq."],
        "Right Option":
            ["Wahltaste rechts", "Option droite", "Opción dcha."],
        "Clear":
            ["Clear", "Effacer", "Borrar"],
        "Left Ctrl":
            ["Strg links", "Ctrl gauche", "Ctrl izq."],
        "Right Ctrl":
            ["Strg rechts", "Ctrl droite", "Ctrl dcha."],
        "Left Alt":
            ["Alt links", "Alt gauche", "Alt izq."],
        "Right Alt":
            ["Alt Gr", "Alt Gr", "Alt Gr"],
        "Home":
            ["Pos1", "Début", "Inicio"],
        "End":
            ["Ende", "Fin", "Fin"],
        "PageUp":
            ["Bild auf", "Page préc.", "Re Pág"],
        "PageDown":
            ["Bild ab", "Page suiv.", "Av Pág"],
        "Up":
            ["Pfeil hoch", "Haut", "Arriba"],
        "Down":
            ["Pfeil runter", "Bas", "Abajo"],
        "Left":
            ["Pfeil links", "Gauche", "Izquierda"],
        "Right":
            ["Pfeil rechts", "Droite", "Derecha"],
        "Backspace":
            ["Rücktaste", "Retour arrière", "Retroceso"],
        "Insert":
            ["Einfg", "Inser", "Insertar"],
        "Escape":
            ["Esc", "Échap", "Esc"],
        "CapsLock":
            ["Feststelltaste", "Verr. maj", "Bloq Mayús"],
        "Left GUI":
            ["Windows links", "Windows gauche", "Windows izq."],
        "Right GUI":
            ["Windows rechts", "Windows droite", "Windows dcha."],
        "Application":
            ["Kontextmenü", "Menu contextuel", "Menú contextual"],
    ]
}
