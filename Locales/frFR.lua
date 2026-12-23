-- =========================================================================
--  OneUI — Locales/frFR.lua
--  Une clé absente ici retombe sur enUS. Mettre `true` pour « identique à
--  l'anglais » plutôt que de recopier la chaîne.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI

OUI:RegisterLocale("frFR", {
    -- Fenêtre d'options
    ["OneUI"]              = true,
    ["Interface"]               = true,
    ["Quality of life"]         = "Qualité de vie",
    ["Tools"]                   = "Outils",
    ["Classes"]                 = true,
    ["Content scale"]           = "Vue compacte",
    ["Content scale tip"] =
        "Rapetisse tout ce qui est dans la fenêtre sans toucher à la fenêtre "
        .. "elle-même : il y tient donc plus de réglages. Cliquez pour choisir "
        .. "une taille.",
    ["Scale percent"]           = "%d %%",
    ["Slider value tip"] =
        "Clic droit pour saisir une valeur exacte. Entrée valide, Échap annule.",
    -- Recherche d'options (UI/Config/Search.lua)
    ["Search settings"]         = "Rechercher un réglage…",
    ["No results"]              = "Aucun réglage ne correspond à cette recherche.",
    ["More results hint"]       = "D'autres réglages correspondent : précisez la recherche pour les voir.",
    ["Edit mode"]               = "Mode édition",
    ["Leave edit mode"]         = "Quitter le mode édition",
    ["Edit mode tip"] =
        "Active d'un coup tous les aperçus de cadre et déverrouille toutes les "
        .. "positions. En sortir remet tout comme avant.",
    ["Center on screen"]        = "Centrer horizontalement",
    ["Center on screen tip"] =
        "Garde le cadre au milieu de l'écran, de gauche à droite : il ne se déplace "
        .. "plus que vers le haut ou le bas.",
    ["Yes"]                     = "Oui",
    ["Cancel"]                  = "Annuler",
    ["Open OneUI"]         = "Ouvrir OneUI",
    ["Login hint"]              = "Tapez /oui pour ouvrir les options.",
    ["Module disabled tooltip"] = "Ce module est désactivé.",
    ["Version"]                 = true,
    ["Blocked action watch"]    = "Veille des actions bloquées :",
    ["Blocked action needs errors"] =
        "L'affichage des erreurs Lua a été allumé : le jeu ne signale les actions bloquées " ..
        "qu'à cette condition. Il retrouvera son état en éteignant la veille.",
    ["On"]                      = "activée",
    ["Off"]                     = "désactivée",

    -- Modules annoncés (Modules/Upcoming.lua)
    ["Coming soon"]             = "Bientôt disponible",
    ["Coming soon notice"] =
        "Ce module n'est pas encore écrit. Les réglages ci-dessous montrent ce qu'il proposera.",
    ["Coming soon tooltip"]     = "Pas encore disponible.",
    ["Coming soon suffix"]      = " (Prochainement)",

    -- Catégorie « Import / export » et sa page Profiles
    ["Import / export"]         = true,
    ["Backup and sharing"]      = "Sauvegarde et partage",
    ["Export settings"]         = "Exporter les réglages",
    ["Export"]                  = "Exporter",
    ["Export settings tip"] =
        "Ouvre une fenêtre contenant un code texte de tous les réglages du profil courant. "
        .. "Copiez-le pour en garder une sauvegarde, le passer à un autre compte, ou le partager.",
    ["Export copy hint"]        = "Le code est sélectionné : Ctrl+C le copie. Échap ferme.",
    ["Export failed"]           = "Échec de l'export : un réglage n'a pas pu être écrit.",
    ["Import settings"]         = "Importer des réglages",
    ["Import"]                  = "Importer",
    ["Import settings tip"] =
        "Collez un code exporté depuis OneUI, puis appliquez-le : vous choisissez "
        .. "alors s'il remplace le profil courant ou s'il part dans un profil tout neuf.",
    ["Import paste hint"]       = "Ctrl+V colle. Échap ferme.",
    ["Apply"]                   = "Appliquer",
    ["Import invalid"]          = "Ce code n'est pas un export OneUI valide.",
    ["Import newer"] =
        "Ce code vient d'une version plus récente de OneUI : mettez l'addon à jour, "
        .. "puis réimportez.",
    ["Import destination"] =
        "Où mettre les réglages importés ? Le profil courant serait remplacé ; un nouveau "
        .. "profil ne touche à rien d'autre.",
    ["Current profile"]         = "Profil courant",
    ["New profile"]             = "Nouveau profil",
    ["Import applied"]          = "Réglages importés.",
    ["Import applied to new"]   = "Réglages importés dans le nouveau profil « %s ».",

    -- Module Profiles
    ["Profiles"]                = "Profils",
    ["Active profile"]          = "Profil actif",
    ["Active profile tip"] =
        "Le profil de réglages que ce personnage utilise. Chaque personnage choisit le "
        .. "sien ; plusieurs personnages peuvent partager le même.",
    -- Le libellé du bouton de création réutilise la clé `Create` existante.
    ["Create blank profile"]    = "Créer un profil vierge",
    ["Create blank profile tip"] =
        "Crée un profil où chaque réglage revient à sa valeur d'origine, et y fait "
        .. "basculer ce personnage.",
    ["Duplicate profile"]       = "Dupliquer le profil actif",
    ["Duplicate"]               = "Dupliquer",
    ["Duplicate profile tip"] =
        "Range une copie du profil actif sous un nouveau nom. Ce personnage reste sur "
        .. "le profil courant.",
    ["Other profiles"]          = "Les autres profils",
    ["Other profile"]           = "Autre profil",
    ["Other profile tip"] =
        "Choisissez le profil sur lequel porte l'action ci-dessous.",
    ["Copy into active"]        = "Remplacer le profil actif",
    -- Pas la clé `Copy` : elle existe déjà avec un autre sens (« Copie »).
    ["Copy profile"]            = "Copier",
    ["Copy into active tip"] =
        "Remplace tous les réglages du profil actif par une copie du profil choisi "
        .. "au-dessus, après une confirmation.",
    ["Delete profile"]          = "Supprimer le profil actif",
    ["Delete"]                  = "Supprimer",
    ["Delete profile tip"] =
        "Supprime définitivement le profil actif, après une confirmation. Ce personnage "
        .. "retombe alors sur le profil par défaut ; un autre personnage qui utilisait le "
        .. "profil supprimé repartira sur un profil vierge du même nom.",
    ["Delete profile confirm"] =
        "Supprimer définitivement le profil « %s » ? Ce personnage retombera sur le profil "
        .. "par défaut.",
    ["Profile deleted"]         = "Profil « %s » supprimé.",
    ["No other profile"]        = "Il n'y a pas encore d'autre profil.",
    ["Pick a profile first"]    = "Choisissez d'abord un profil au-dessus.",
    ["No profile picked"]       = "(choisir un profil)",
    ["New profile name"]        = "Nom du nouveau profil :",
    ["Profile exists"]          = "Un profil porte déjà ce nom.",
    ["Profile created"]         = "Profil « %s » créé ; ce personnage l'utilise désormais.",
    ["Profile duplicated"]      = "Profil actif dupliqué sous « %s ».",
    ["Profile copied"]          = "Réglages copiés depuis le profil « %s ».",
    ["Copy profile confirm"] =
        "Remplacer tous les réglages du profil actif (« %s ») par une copie de « %s » ?",

    -- Module GameSettings
    ["Game settings"]           = "Réglages du jeu (entre personnages)",
    ["Game settings note"] =
        "Cette page copie les réglages du jeu d'un personnage pour les réimporter "
        .. "sur un autre, typiquement un reroll tout neuf. Par exemple : l'activation "
        .. "des ressources personnelles, le nombre de barres d'action, les réglages "
        .. "des cadres de raid.\n\n"
        .. "1) Sur le personnage bien réglé, cliquez sur Mettre à jour.\n"
        .. "2) Sur le nouveau, choisissez le personnage source puis Appliquer. "
        .. "L'interface se recharge toute seule.\n"
        .. "3) La disposition des éléments n'est pas gérée ici mais dans le mode "
        .. "Édition : chargez-y celle que vous avez enregistrée.",
    ["Snapshot"]                = "Relevé",
    ["Update configuration"]    = "Mettre à jour la configuration de ce personnage",
    ["Update"]                  = "Mettre à jour",
    ["Update configuration tip"] =
        "Photographie les options du jeu propres à ce personnage — tout ce que vous "
        .. "avez changé dans ses réglages, cases des barres d'action comprises. Le "
        .. "relevé est visible de tous les personnages : un petit nouveau peut l'importer.",
    ["Auto snapshot"]           = "Mettre à jour automatiquement à la déconnexion",
    ["Auto snapshot tip"] =
        "Met à jour la configuration relevée de ce personnage à chaque déconnexion, "
        .. "pour que ce qu'on importe ailleurs ne soit jamais périmé.",
    ["Snapshot refused"]        = "Le jeu a refusé de lister ses réglages ; rien n'a été relevé.",
    ["Snapshot taken"] =
        "Réglages du jeu relevés : %d réglages écartés des défauts du jeu, "
        .. "plus les cases des barres d'action.",
    ["Source character"]        = "Personnage source",
    ["Source character tip"] =
        "Le personnage dont les réglages seront appliqués par les boutons du dessous. "
        .. "La date dit quand son relevé a été pris.",
    ["No snapshot yet"]         = "Aucun autre personnage n'a encore été relevé.",
    ["No snapshot picked"]      = "(choisir un personnage)",
    ["Pick a snapshot first"]   = "Choisissez d'abord un personnage au-dessus.",
    ["Apply snapshot"]          = "Appliquer à ce personnage",
    ["Apply snapshot tip"] =
        "Écrit les réglages du jeu relevés sur ce personnage, après confirmation, "
        .. "puis recharge l'interface.",
    ["Apply snapshot confirm"] =
        "Appliquer à ce personnage les réglages du jeu relevés sur « %s » ? "
        .. "L'interface se rechargera aussitôt.",
    ["Delete snapshot"]         = "Supprimer ce relevé",
    ["Delete snapshot tip"]     = "Retire de la liste le relevé du personnage choisi.",
    ["Delete snapshot confirm"] = "Supprimer le relevé de « %s » ?",

    -- Module Quest
    ["Quest"]                   = "Quête",
    ["Automation"]              = "Automatisation",
    ["Auto-accept quests"]      = "Accepter automatiquement les quêtes",
    ["Auto-accept quests tip"] =
        "Accepte automatiquement les quêtes proposées par les PNJ et les objets de quête.",
    ["Escort quests not auto-accepted"] =
        "Les quêtes d'escorte que vous prenez ne sont pas acceptées automatiquement. Celles "
        .. "lancées par un membre du groupe le sont.",
    ["Auto-turn-in quests"]     = "Rendre automatiquement les quêtes",
    ["Auto-turn-in quests tip"] =
        "Termine la quête et prend la récompense automatiquement lorsqu'il n'y en a qu'une.",
    ["Filters"]                 = "Filtres",
    ["Skip trivial quests"]     = "Ignorer les quêtes de bas niveau",
    ["Skip trivial quests tip"] = "Ne touche pas aux quêtes grises (triviales).",
    ["Bypass modifier"]         = "Maintenir pour ignorer",
    ["Bypass modifier tip"]     = "Maintenez cette touche pour suspendre temporairement l'automatisation.",
    ["Experience bar"]          = "Barre d'expérience",
    ["Completed quests XP"]     = "Afficher l'XP des quêtes terminées",
    ["Completed quests XP tip"] =
        "Sur la barre d'expérience du jeu, un remplissage vert montre où sera votre XP "
        .. "une fois rendues les quêtes que vous avez terminées.",
    ["Show XP rate"]            = "Afficher l'XP par heure et le temps avant le prochain niveau",
    ["Show XP rate tip"] =
        "Un petit texte à l'écran, au format des niveaux de métiers. La moyenne compte l'XP "
        .. "gagnée depuis la connexion ou le dernier rechargement de l'interface.",
    ["XP per hour"]             = "XP par heure",
    ["Time to level"]           = "Prochain niveau",
    ["XP rate waiting"]         = "en attente d'XP",
    ["Thousands"]               = "%sk",
    ["Millions"]                = "%sM",
    ["Decimal separator"]       = ",",
    ["Reset XP rate"]           = "Remettre à zéro l'XP par heure",
    ["Reset XP rate tip"]       = "Recommence la moyenne à partir de maintenant, par exemple après une pause.",
    ["Stat line"]               = "%s : %s",
    ["Duration minutes"]        = "%d min",
    ["Duration hours"]          = "%d h %02d min",
    ["Duration days"]           = "%d j %d h",
    ["None"]                    = "Aucune",
    ["Shift"]                   = "Maj",
    ["Ctrl"]                    = true,
    ["Alt"]                     = true,

    -- Module General
    ["General"]                        = "Général",
    -- Module DarkMode
    ["Enable dark mode"]               = "Activer le mode sombre",
    ["What it darkens"]                = "Ce qu'il assombrit",
    ["Dark action bars tip"]           = "Boutons, bordures et habillage derrière chaque barre d'action.",
    ["Cast bar"]                       = "Barre d'incantation",
    ["Dark cast bar tip"]              = "Votre barre d'incantation et celle de votre cible.",
    ["Dark unit frames tip"] =
        "Cadres du joueur, du familier, de la cible, de la cible de la cible et du focus. "
        .. "Les cadres de boss, de groupe et de raid ne sont pas touchés.",
    ["Buffs and debuffs"]              = "Buffs et debuffs",
    ["Dark auras tip"]                 = "Icônes d'auras, leurs bordures et leurs minuteurs.",
    ["Tooltip"]                        = "Infobulle",
    ["Dark tooltip tip"] =
        "La bordure de l'infobulle. Son fond reste tel que le jeu l'a réglé.",
    ["Spellbook"]                      = "Grimoire",
    ["Dark spellbook tip"] =
        "La fenêtre de sorts et de talents : son habillage, ses onglets et ses "
        .. "encadrés. Les icônes de sorts gardent leur contour, qui dit de quelle "
        .. "nature ils sont.",
    ["Cooldown manager"]               = "Gestionnaire de temps de recharge",
    ["Dark cooldown manager tip"]      = "Les barres du gestionnaire de temps de recharge et leurs icônes.",
    ["Dark personal resources tip"] =
        "Les barres de vie et de ressource affichées sous le personnage.",
    ["Dark nameplates tip"] =
        "Le cadre autour de chaque barre d'infos : contours de la barre de vie et "
        .. "de la barre de sorts. Les barres elles-mêmes, la surbrillance de la "
        .. "cible et les icônes gardent leurs couleurs.",
    -- Module PersonalResource
    ["Personal resources"]             = "Ressources personnelles",
    ["Show personal resources"]        = "Afficher les ressources personnelles",
    ["Show personal resources tip"] =
        "Le réglage du jeu lui-même : affiche vos barres de vie et de ressource "
        .. "sous le personnage. Le changer est refusé en combat.",
    ["Druid mana bar"]                 = "Barre de mana",
    ["Druid mana hide in mana form"]   = "Masquer dans une forme à mana",
    ["Druid mana hide in mana form tip"] =
        "Cache la barre quand la barre de ressource du jeu montre déjà votre mana.",
    ["Druid mana show"]                = "Afficher une barre de mana séparée",
    ["Druid mana show tip"] =
        "Ajoute une barre qui montre toujours votre mana, même transformé. "
        .. "Faites-la glisser pour la placer.",
    ["Druid mana lock"]                = "Verrouiller la position",
    ["Druid mana lock tip"]            = "La barre ne se déplace plus à la souris.",
    ["Druid mana width"]               = "Largeur",
    ["Druid mana height"]              = "Hauteur",
    ["Health bar"]                     = "Barre de vie",
    ["Resource bar"]                   = "Barre de ressource",
    ["Personal markers"]               = "Repères",
    ["Personal marker"]                = "Repère %d",
    ["Personal marker tip"] =
        "Trace un trait blanc en travers de la barre de ressource, à cette valeur de "
        .. "ressource — 30 marque trente points, quel que soit le maximum de la barre. Zéro "
        .. "le retire, et un repère au-delà du maximum du moment reste éteint.",
    ["Personal no text"]               = "N'afficher aucun texte",
    ["Personal no text tip"] =
        "Masque le texte du jeu sur cette barre, sans rien écrire à la place.",
    ["Personal no text needs bar text"] =
        "Sans effet si « Afficher le texte de la barre » est décoché dans le mode "
        .. "Édition : le jeu n'écrit alors rien à masquer.",
    ["No text active"]                 = "Décochez d'abord « N'afficher aucun texte ».",
    ["Personal value text"]            = "Texte en valeur",
    ["Personal value text tip"] =
        "Écrit la valeur actuelle sur cette barre, à la place du texte du jeu.",
    ["Personal percent text"]          = "Texte en pourcentage",
    ["Personal percent text tip"] =
        "Écrit le pourcentage sur cette barre, à la place du texte du jeu.",
    ["Personal value anchor"]          = "Position de la valeur",
    ["Personal percent anchor"]        = "Position du pourcentage",
    ["Personal anchor tip"]            = "Le côté de la barre où ce texte se pose.",
    ["Anchor left"]                    = "À gauche",
    ["Anchor center"]                  = "Au centre",
    ["Anchor right"]                   = "À droite",
    ["Personal text size"]             = "Taille du texte",
    ["Personal text size tip"]         = "Corps du texte de la valeur et du pourcentage.",
    ["Needs value text"]               = "Activez d'abord le texte en valeur.",
    ["Needs percent text"]             = "Activez d'abord le texte en pourcentage.",
    ["Personal text needs one"]        = "Activez d'abord la valeur ou le pourcentage.",
    -- Module General (suite)
    ["Camera"]                         = "Caméra",
    ["Max camera distance"]            = "Augmenter la distance maximale de la caméra",
    ["Max camera distance tip"] =
        "Permet à la caméra de reculer plus loin que ce que le client autorise par défaut.",
    ["Camera zoom factor"]             = "Facteur de zoom",
    ["Camera zoom factor tip"] =
        "Multiplie la limite de recul du client. 2,9 est le maximum qu'il accepte.",
    -- La touche est dans l'intitulé de la section : « menu du jeu » ne désigne
    -- rien pour qui ne l'a jamais lu écrit, alors que tout le monde connaît le
    -- menu qui s'ouvre sur Échap.
    ["Game menu"]                      = "Menu du jeu (Échap)",
    ["Compact game menu"]              = "Réduire le menu du jeu",
    ["Compact game menu tip"] =
        "Rapetisse le menu ouvert par Échap, que le client dessine très grand.",
    ["Game menu scale"]                = "Taille du menu",
    ["Game menu scale tip"]            = "Taille du menu Échap, en pourcentage de celle du client.",
    -- Module Queue (`Modules/Queue.lua`), chargé sur les deux clients.
    ["Queues"]                         = "Files d'attente",
    ["Queue popup timer"]              = "Afficher un minuteur sur les fenêtres de file",
    ["Queue popup timer tip"] =
        "Décompte le temps restant pour accepter une entrée en donjon, en raid, en arène ou en champ de bataille.",
    ["Auto-repair"]                    = "Réparation automatique",
    ["Auto-repair tip"] =
        "Répare à chaque marchand, en puisant d'abord dans les fonds de guilde, puis dans votre bourse.",
    ["Repaired from guild"]            = "Réparé pour %s sur les fonds de guilde.",
    ["Repaired from purse"]            = "Réparé pour %s.",
    ["Repair too expensive"]           = "Pas assez d'argent pour réparer : il faut %s.",
    ["Auction house"]                  = "Hôtel des ventes",
    ["Auction current expansion"]      = "Extension actuelle uniquement",
    ["Auction current expansion tip"] =
        "Limite la navigation de l'hôtel des ventes aux objets de l'extension actuelle.",
    ["Annoyances"]                     = "Nuisances",
    ["Skip cinematics"]                = "Passer les cinématiques",
    ["Skip cinematics tip"] =
        "Vidéos, cinématiques et scènes en jeu s'arrêtent d'elles-mêmes, sans rien vous demander.",
    ["Hide talking heads"]             = "Masquer les têtes parlantes",
    ["Hide talking heads tip"] =
        "Masque le cadre de tête parlante qui apparaît pendant les quêtes et les donjons.",
    ["Hide Lua errors"]                = "Masquer les erreurs Lua",
    ["Hide Lua errors tip"] =
        "Supprime la fenêtre d'erreur. Les erreurs restent transmises aux gestionnaires d'erreurs.",
    ["Hide waystone discoveries"]      = "Masquer la découverte des pierres d'accès",
    ["Hide waystone discoveries tip"] =
        "Fait taire la bannière qui annonce la pierre d'accès après chaque boss de donjon. "
        .. "La pierre elle-même apparaît et fonctionne toujours.",
    ["Hide death effect"]              = "Masquer l'effet de mort",
    ["Hide death effect tip"] =
        "Retire l'écran gris et flou quand vous êtes mort. Le réglage du jeu revient tel "
        .. "qu'il était quand vous décochez la case.",


    -- Module Character
    ["Character sheet"]                = "Fiche de personnage",
    ["Item details"]                   = "Détails des objets",
    ["Show average item level"]        = "Afficher le niveau d'objet du personnage",
    ["Show average item level tip"] =
        "Écrit le niveau d'objet moyen au-dessus des armes. C'est celui que vous portez, "
        .. "pas celui que vos sacs promettent.",
    ["Item level headline"]            = "Niveau d'objet : %s",
    ["Item level decimals"]            = "Décimales",
    ["Item level decimals tip"] =
        "Précision du niveau d'objet du personnage. À zéro, il est arrondi à l'entier.",
    ["Show item level"]                = "Afficher le niveau d'objet des pièces",
    ["Show item level on slots tip"] =
        "Affiche le niveau d'objet de chaque pièce équipée à côté de son emplacement, mise à "
        .. "l'échelle comprise.",
    ["Show upgrade level"]             = "Afficher le niveau d'amélioration",
    ["Show upgrade level tip"] =
        "Affiche le rang d'amélioration à côté du niveau d'objet, entre parenthèses. Les deux "
        .. "prennent la couleur de la piste d'amélioration : orange pour le mythe, violet pour "
        .. "l'héroïque, bleu pour le champion, vert pour le vétéran, blanc en dessous.",
    ["Show enchants"]                  = "Afficher les enchantements",
    ["Show enchants tip"] =
        "Vert sur chaque emplacement qui peut recevoir un enchantement et en a un, rouge sur ceux qui n'en ont pas.",
    ["Show missing enchants"]          = "Afficher les enchantements manquants",
    ["Show missing enchants tip"] =
        "Une petite icône d'enchantement à côté de chaque pièce où un enchantement est suivi : "
        .. "en couleur si la pièce est enchantée, quel que soit le rang ; grise sinon. Le survol "
        .. "donne l'enchantement. Les enchantements à suivre se choisissent dans "
        .. "Outils > Suivi des enchantements.",
    ["Show gems"]                      = "Afficher les gemmes",
    ["Show gems tip"] =
        "Vert quand toutes les châsses sont serties, rouge dès qu'il en reste une vide.",
    ["Bags and bank"]                  = "Sacs et banque",
    ["Show item level in bags"]        = "Afficher le niveau d'objet des équipements dans le sac",
    ["Show item level in bags tip"] =
        "Inscrit le niveau d'objet sur chaque pièce d'équipement dans les sacs, la banque et la banque de bataillon.",
    ["Enchant badge"]                  = "Enchantement",
    ["No enchant hint"]                = "Cet emplacement peut être enchanté et ne l'est pas.",
    ["Empty socket"]                   = "Châsse vide",

    -- Modules ActionBars et UnitFrames
    ["Action bars"]                    = "Barres d'action",
    ["Input"]                          = "Saisie",
    ["Cast on key down"]               = "Lancer les actions",
    ["Cast on key down tip"] =
        "Si l'action part au moment où la touche s'enfonce, ou quand elle remonte. Vaut pour "
        .. "toutes les barres d'action, et pour les clics comme pour les touches.",
    ["Game default"]                   = "Défaut du jeu",
    ["Key down"]                       = "À l'enfoncement",
    ["Key up"]                         = "Au relâchement",
    ["Unit frames"]                    = "Cadres d'unités",
    ["Appearance"]                     = "Apparence",
    ["Dark mode"]                      = "Mode sombre",
    ["Dark mode tip"]                  = "Assombrit l'habillage pour qu'il se fonde dans l'écran.",
    ["Class-colored health"]           = "Barres de vie aux couleurs de classe",
    ["Class-colored health tip"]       = "Colore chaque barre de vie selon la classe de l'unité.",
    ["Hide reputation color"]          = "Masquer la couleur de réputation",
    ["Hide reputation color tip"] =
        "Retire la plaque aux couleurs de la faction posée derrière le nom, sur le cadre de la " ..
        "cible et sur celui du focus.",
    ["Show spec icon"]                 = "Afficher l'icône de spécialisation",
    ["Show spec icon tip"] =
        "Remplace le portrait par l'icône de spécialisation sur les cadres du joueur, de la cible, " ..
        "du focus et de la cible de la cible. La spécialisation d'un autre joueur n'est connue que " ..
        "lorsque le jeu peut l'inspecter, ce qui suppose qu'il soit à proximité ; d'ici là le " ..
        "portrait est laissé tel quel.",
    ["Decorations"]                    = "Décorations",
    ["Hide rested effect"]             = "Masquer l'effet de repos",
    ["Hide rested effect tip"] =
        "Retire l'animation que le jeu joue sur votre portrait lorsque vous êtes "
        .. "reposé, ainsi que la bande dorée qu'elle allume sur votre nom.",
    ["Hide corner icon"]               = "Masquer l'icône de coin",
    ["Hide corner icon tip"] =
        "Retire la pastille que le jeu dessine dans le coin de votre portrait.",
    ["Hide combat glow"]               = "Masquer la lueur de combat",
    ["Hide combat glow tip"] =
        "Retire la lueur clignotante posée autour de chaque cadre engagé : le vôtre, celui de "
        .. "votre familier, de votre cible, de votre focus et des boss.",
    ["Hide PvP icon"]                  = "Masquer l'icône JcJ",
    ["Frame diagnostic"] =
        "Pourquoi la barre de la cible ou du focus n'a pas la couleur de sa classe :",
    ["Frame diagnostic secret"]        = "secret",
    ["Frame diagnostic arena"]         = "par la spé d'arène :",
    ["Frame diagnostic absent"]        = "unité absente",
    ["Frame diagnostic unavailable"]   = "Le module des cadres d'unités ne tourne pas.",
    ["Hide PvP icon tip"] =
        "Retire l'icône JcJ et le badge de prestige des cadres du joueur, de la cible et du focus.",
    ["Party frames"]                   = "Cadres de groupe",
    ["Enlarge party frames"]           = "Agrandir les cadres de groupe",
    ["Enlarge party frames tip"] =
        "Agrandit les cadres de groupe au-delà du maximum qu'autorise le curseur du mode Édition.",
    ["Party frame scale"]              = "Échelle des cadres de groupe",
    ["Party frame scale tip"] =
        "Pourcentage de la taille d'origine. 100 % est la taille que les cadres ont déjà.",
    ["Raid frames"]                    = "Cadres de raid",
    ["Enlarge raid frames"]            = "Agrandir les cadres de raid",
    ["Enlarge raid frames tip"] =
        "Agrandit les cadres de raid du jeu, tous les groupes d'un coup, au-delà de ce que le jeu permet.",
    ["Raid frame scale"]               = "Échelle des cadres de raid",
    ["Raid frame scale tip"] =
        "Pourcentage de la taille d'origine. 100 % est la taille que les cadres ont déjà.",
    ["Arena frames"]                   = "Cadres d'arène",
    ["Enlarge arena frames"]           = "Agrandir les cadres d'arène",
    ["Enlarge arena frames tip"] =
        "Agrandit les cadres des adversaires en arène au-delà du maximum qu'autorise le curseur "
        .. "du mode Édition. La taille se pose pendant la phase de préparation : le jeu refuse "
        .. "de redimensionner ces cadres pendant le combat.",
    ["Arena frame scale"]              = "Échelle des cadres d'arène",
    ["Arena frame scale tip"] =
        "Pourcentage de la taille d'origine. 100 % est la taille que les cadres ont déjà.",

    -- Module CooldownManager
    ["Tracked buffs"]                  = "Suivi des améliorations",
    ["Center tracked buffs"]           = "Garder les améliorations groupées au centre",
    ["Center tracked buffs tip"] =
        "Le jeu réserve une place par amélioration suivie et la laisse vide quand l'amélioration "
        .. "tombe : celles qui restent affichées demeurent écartées. Ce réglage les retasse "
        .. "ensemble, au milieu de la rangée.",


    -- Module Chat
    ["Chat"]                           = true,
    ["History"]                        = "Historique",
    ["Keep history"]                   = "Conserver l'historique après un rechargement",
    ["Keep history tip"]               = "Restaure les derniers messages après un /reload ou une reconnexion.",
    ["Chat history separator"]         = "----- session précédente -----",
    ["Drag to resize"]                 = "Ajuster la hauteur en tirant l'onglet",
    ["Drag to resize tip"] =
        "Tirez un onglet du chat vers le haut ou vers le bas pour en changer la hauteur. "
        .. "Un simple clic continue de changer d'onglet, et la nouvelle taille est retenue "
        .. "par le jeu lui-même.",
    ["Unify group colors"]             = "Une seule couleur pour le groupe",
    ["Unify group colors tip"] =
        "Groupe, instance et raid prennent la couleur du chat de groupe : une conversation "
        .. "avec les mêmes gens garde la même couleur partout. Les avertissements de raid "
        .. "gardent la leur.",
    ["Copy"]                           = "Copie",
    ["Copy button"]                    = "Afficher un bouton de copie sur le chat",
    ["Copy button tip"] =
        "Ajoute un bouton discret dans le coin haut-droit de chaque fenêtre de chat.",
    ["Copy chat"]                      = "Copier le chat",
    ["Copy chat hint"] =
        "Sélectionnez ce que vous voulez, Ctrl+C pour copier. Ctrl+A sélectionne tout.",

    -- Bouton de l'addon (module General)
    ["Buttons"]                        = "Boutons",
    ["Minimap button"]                 = "Afficher le bouton OneUI sur la minicarte",
    ["Minimap button tip"] =
        "Clic gauche : options — la liste d'addons, une fois qu'ils sont regroupés\n"
        .. "Clic droit : options\n"
        .. "Glisser : déplacer autour de la minicarte",

    ["Addon buttons empty"]            = "Aucune icône d'addon à afficher.",
    ["Group addon buttons"]            = "Regrouper les boutons d'addons",
    ["Group addon buttons warning"] =
        "Le clic gauche sur le bouton de minicarte ouvre alors la liste des addons : "
        .. "les options de OneUI passent au clic droit. Glissez le nom d'un addon dans la "
        .. "liste pour changer sa place.",
    ["Group addon buttons tip"] =
        "Range les boutons de minicarte des autres addons dans un tiroir. Clic gauche sur le "
        .. "bouton OneUI pour les retrouver. Éteindre le réglage remet chaque bouton "
        .. "exactement où il était.",

    -- Module Teleports
    ["Teleports"]                      = "Téléportations",
    ["Menu"]                           = true,
    ["Teleport menu"]                  = "Afficher un bouton de téléportation sur la minicarte",
    ["Teleport menu tip"] =
        "Ajoute un bouton à côté de la minicarte : vos pierres de foyer, et les donjons de la "
        .. "saison en cours dans un sous-menu. Un clic sur une ligne l'utilise.",
    ["Teleport in combat"]             = "Le menu de téléportation ne s'ouvre pas en combat.",
    ["Hearthstones"]                   = "Pierres de foyer",
    ["Hearthstone choice"]             = "Pierre de foyer personnalisée",
    ["Hearthstone choice tip"] =
        "Quelle pierre de foyer le menu propose. Elles partagent toutes le même temps de "
        .. "recharge et vont toutes au même endroit : le menu n'en montre donc qu'une, celle "
        .. "que vous préférez regarder. La liste ne contient que celles que ce personnage "
        .. "possède.",
    ["Other expansions"]               = "Autres extensions",
    ["Teleport macro"]                 = "Macro pour la barre d'action",
    ["Teleport macro tip"] =
        "Crée une macro qui ouvre ce menu. Glissez-la depuis la fenêtre des macros sur une barre "
        .. "d'action : un emplacement n'accepte que ce que le jeu y range, et une macro en fait "
        .. "partie.",
    ["Create"]                         = "Créer",
    ["Teleport macro name"]            = "Téléportation",
    ["Teleport macro created"] =
        "Macro « %s » créée. Ouvrez la fenêtre des macros et glissez-la sur une barre d'action.",
    ["Teleport macro updated"]         = "La macro « %s » est déjà là, et à jour.",
    ["Teleport macro failed"]          = "Plus d'emplacement de macro libre : libérez-en un et réessayez.",
    -- Toutes les familles commencent par « Voie » : voie héroïque, voie
    -- temporelle. Un seul préfixe suffit donc, et il les prend toutes — y
    -- compris celles qu'une extension ajoutera.
    ["Teleport spell prefixes"]        = "Voie",
    -- L'article initial des noms de donjon. Les descriptions de sort le
    -- contractent ou l'élident (« du val Aveuglant ») : le nom d'une carte ne
    -- s'y retrouve qu'une fois son article retiré.
    ["Dungeon name articles"]          = "Le,La,Les,L'",

    -- Module Bags
    ["Bags and repairs"]               = "Sacs & Réparations",
    ["Sold junk"]                      = "Camelote vendue pour %s.",
    ["Merchants"]                      = "Marchands",
    ["Auto-sell junk"]                 = "Vendre automatiquement la camelote",
    ["Auto-sell junk tip"]             = "Vend les objets gris à chaque marchand.",
    ["Skip sell confirmation"]         = "Passer la confirmation de vente",
    ["Skip sell confirmation tip"] =
        "Répond à la fenêtre qui s'ouvre quand vous vendez un butin encore échangeable ou " ..
        "remboursable.",
    ["Skip sell confirmation warning"] =
        "Cette fenêtre est la dernière étape avant que l'objet cesse d'être échangeable et " ..
        "remboursable. Avec ce réglage, un clic de trop le vend pour de bon.",
    ["Confirmations"]                  = true,
    ["Fill delete confirmation"]       = "Remplir la confirmation de destruction",
    ["Fill delete confirmation tip"] =
        "Saisit le mot de confirmation à votre place quand la destruction d'un objet le demande.",

    -- Module Keystones
    ["Keystones"]                      = "Clés mythiques",
    ["Answer keys request"]            = "Répondre à !keys dans le chat",
    ["Answer keys request tip"] =
        "Répond avec votre clé quand quelqu'un tape !keys en groupe, en raid, en instance ou en "
        .. "guilde. Jamais à un chuchotement ni dans un canal public.",
    ["Auto slot keystone"]             = "Insérer la clé automatiquement",
    ["Auto slot keystone tip"] =
        "Place votre clé dans la fontaine de puissance dès qu'elle s'ouvre. Une clé déjà posée "
        .. "par quelqu'un d'autre n'est pas touchée.",
    ["No keystone"]                    = "Pas de clé.",
    ["Objective tracker"]              = "Suivi d'objectifs",
    ["Key timer only"]                 = "Ne garder que la clé dans le suivi",
    ["Key timer only tip"] =
        "Pendant une clé, masque tout le reste du suivi d'objectifs : campagne, quêtes, hauts "
        .. "faits, métiers. Tout revient à la fin de la clé.",
    ["Dungeon dialogue"]               = "Dialogues de donjon",
    ["Auto dungeon gossip"]            = "Parler aux PNJ à votre place",
    ["Auto dungeon gossip tip"] =
        "Valide les dialogues à votre place pour aller plus vite : Algeth'ar, la Fosse de "
        .. "Saron, le chaudron de Maisara, etc.",

    -- Module GroupFinder
    ["Group finder"]                   = "Recherche de groupe",
    ["Signing up"]                     = "Inscription",
    ["Keep signup note"]               = "Conserver la note d'inscription",
    ["Keep signup note tip"] =
        "Retient ce que vous écrivez dans la note de candidature et le remet la fois suivante.",
    ["Auto role check"]                = "Valider les vérifications de rôle",
    ["Auto role check tip"] =
        "Répond automatiquement à la vérification des rôles, avec ceux que vous aviez déjà "
        .. "choisis. La fenêtre du jeu ne s'affiche pas.",

    -- Panneau de filtres de la recherche personnalisée
    ["Premade filter panel"]           = "Panneau de filtres sur la recherche",
    ["Premade filter panel tip"] =
        "Ancre un panneau de filtres à droite de la recherche de groupe personnalisée : "
        .. "difficulté, nombre par rôle, taille du groupe, instance précise. Sans rien "
        .. "régler, il ne cache rien. Le panneau se déplace en le faisant glisser ; la "
        .. "petite flèche à côté du bouton d'actualisation le range.",
    ["Stow filter panel"]              = "Ranger le panneau de filtres",
    ["Show filter panel"]              = "Ressortir le panneau de filtres",
    ["Stow filter panel tip"] =
        "Replie le panneau sans toucher à ses filtres : ils continuent d'agir. "
        .. "Un second clic le ressort.",
    ["Hide declined groups"]           = "Masquer les groupes qui ont refusé",
    ["Hide declined groups tip"] =
        "Cache les annonces qui ont décliné votre candidature, y compris celles qui se sont "
        .. "remplies avant de répondre. Elles reviennent quand le jeu oublie la candidature. "
        .. "Vaut dans tous les onglets, même là où ce panneau ne s'affiche pas.",
    ["Search"]                         = "Rechercher",
    ["Search tip"]                     = "Relance la recherche en cours, pour une liste de groupes à jour.",
    ["Reset filters tip"]              = "Vide tous les filtres de l'onglet courant. Tous les groupes réapparaissent.",
    ["Difficulty"]                     = "Difficulté",
    ["Normal"]                         = "Normal",
    ["Heroic"]                         = "Héroïque",
    ["Mythic"]                         = "Mythique",
    ["Mythic+"]                        = "Mythique+",
    ["Roles"]                          = "Rôles",
    ["Tanks"]                          = "Tanks",
    ["Healers"]                        = "Soigneurs",
    ["DPS"]                            = true,
    ["Group size"]                     = "Taille du groupe",
    ["Min max tip"] =
        "Au moins le nombre de gauche, au plus celui de droite. Case vide : sans limite.",
    ["Min"]                            = true,
    ["Max"]                            = true,
    ["Show filter tip"]                = "Décochez pour cacher ces groupes des résultats.",
    ["Arena bracket"]                  = "Type d'arène",
    ["2v2"]                            = true,
    ["3v3"]                            = true,
    ["Dungeons"]                       = "Donjons",
    ["Raids"]                          = true,
    -- Module Bags : le ramassage
    ["Looting"]                        = "Ramassage des monstres",
    ["Fast loot"]                      = "Ramassage rapide",
    ["Fast loot tip"] =
        "Prend tout dès l'ouverture d'un cadavre : la fenêtre de butin n'apparaît plus. "
        .. "Seulement quand le butin automatique est déjà actif, ou sa touche maintenue.",
    -- Module RaidCooldowns
    ["Bloodlust and battle res"]       = "BL & Résurrections",
    ["Battle resurrections"]           = "Résurrections de combat",
    ["Battle res tracker"]             = "Suivi des résurrections de combat",
    ["Battle res tracker tip"] =
        "Affiche le nombre de résurrections de combat restantes et le délai avant la suivante.",
    ["Battle res size"]                = "Taille de l'icône",
    ["Battle res size tip"] =
        "Côté de l'icône, en pixels. Elle se déplace à la souris.",
    ["Battle res shaded"]              = "Contour sombre sur l'icône",
    ["Battle res shaded tip"] =
        "Pose le contour sombre de l'addon autour de l'icône, comme le mode sombre le fait sur "
        .. "les icônes d'auras. Celui-ci est son propre réglage : le mode sombre ailleurs n'en "
        .. "décide pas.",
    ["Lock battle res"]                = "Verrouiller la position de l'icône",
    ["Lock battle res tip"]            = "Fige l'icône où elle est. Elle continue de compter.",
    ["Battle res preview"]             = "Mode aperçu",
    ["Battle res preview tip"] =
        "Affiche l'icône hors instance, remplie de valeurs d'exemple, pour pouvoir la placer.",

    ["Bloodlust"]                      = "Furie sanguinaire",
    ["Lust tracker"]                   = "Suivi de l'interdiction de BL",
    ["Lust tracker tip"] =
        "Décompte le débuff d'interdiction que toute BL laisse derrière elle. C'est lui, et non "
        .. "la hâte, qui décide du moment où le prochain pull pourra en avoir une.",
    ["Lust size"]                      = "Taille de l'icône",
    ["Lust size tip"]                  = "Côté de l'icône, en pixels. Elle se déplace à la souris.",
    ["Lust shaded"]                    = "Contour sombre sur l'icône",
    ["Lust shaded tip"] =
        "Pose le contour sombre de l'addon autour de l'icône, comme le mode sombre le fait sur "
        .. "les icônes d'auras. Celui-ci est son propre réglage : le mode sombre ailleurs n'en "
        .. "décide pas.",
    ["Lock lust"]                      = "Verrouiller la position de l'icône",
    ["Lock lust tip"]                  = "Fige l'icône où elle est. Elle continue de compter.",
    ["Lust preview"]                   = "Mode aperçu",
    ["Lust preview tip"] =
        "Affiche l'icône avec un décompte d'exemple, pour pouvoir la placer sans attendre un pull.",
    ["Hide lust debuff"]               = "Masquer le débuff dans les affaiblissements",
    ["Hide lust debuff tip"] =
        "Retire le débuff d'interdiction de votre rangée d'affaiblissements, puisque l'icône "
        .. "ci-dessus le décompte déjà. Décocher le remet.",

    -- Module RaidPanel
    ["Group tools"]                    = "Outils de groupe",
    ["Blizzard panel"]                 = "Le panneau du jeu",
    ["World markers"]                  = "Panneau d'outils de groupe",
    ["World markers tip"] =
        "Un panneau avec les huit marqueurs au sol, un rond barré rouge qui les retire tous, une "
        .. "vérification de présence et un pull timer. Il se déplace à la souris, et son coin "
        .. "bas-droit règle sa taille.",
    ["Lock group tools"]               = "Verrouiller la position du panneau",
    ["Lock group tools tip"] =
        "Fige le panneau où il est et range sa poignée. Les boutons continuent de fonctionner.",
    ["Group tools on hover"]           = "N'afficher qu'au survol",
    ["Group tools on hover tip"] =
        "Garde le panneau invisible tant que la souris n'est pas dessus. Il prend toujours la "
        .. "souris là où il se trouve : retenez où vous l'avez posé.",
    ["World marker number"]            = "Marqueur au sol %d",
    ["World marker tip"]               = "Pose ce marqueur au sol là où vous visez.",
    ["Clear markers"]                  = "Retirer les marqueurs",
    ["Clear markers tip"]              = "Retire tous les marqueurs au sol.",
    ["Ready"]                          = "Ready",
    ["Ready check tip"] =
        "Lance une vérification de présence. Demande d'être chef ou promu.",
    ["Pull"]                           = "Pull",
    ["Pull tip"] =
        "Lance le décompte et l'annonce dans le chat du groupe. Demande d'être chef ou promu.",
    ["Pull seconds"]                   = "Pull (%d)",
    ["Pull announce"]                  = "Pull dans %d secondes.",
    ["Pull timer"]                     = "Durée du pull",
    ["Pull timer tip"]                 = "Nombre de secondes décomptées par le bouton de pull.",
    ["Need lead"]                      = "Il faut être chef ou promu pour ça.",

    ["Raid manager"]                   = "Panneau de contrôle",
    ["Hide raid manager"]              = "Masquer le panneau de contrôle du jeu",
    ["Hide raid manager tip"] =
        "Masque l'onglet que le jeu colle contre le bord gauche de l'écran en raid.",

    -- Module CombatLog
    ["Logging"]                        = "Journalisation",
    ["Auto combat logging"]            = "Journalisation automatique des combats",
    ["Auto combat logging tip"] =
        "Lance la journalisation dès l'entrée dans un donjon ou un raid, et la coupe en sortant. "
        .. "La journalisation détaillée est activée avec elle, puis remise comme elle était.",
    ["Combat log armed"] =
        "Journalisation automatique activée. Elle démarrera toute seule dès que vous mettrez les "
        .. "pieds dans un donjon ou un raid, et le dira ici.",
    ["Combat log off"]                 = "Journalisation automatique désactivée.",
    ["Combat log started"] =
        "Journalisation lancée, journalisation détaillée activée. Le fichier est "
        .. "Logs\\WoWCombatLog.txt.",
    ["Combat log stopped"]             = "Journalisation des combats arrêtée.",
    -- Module MythicTimer
    ["Mythic+ timer"]                  = "Chrono mythique+",
    ["Display"]                        = "Affichage",
    ["Show key thresholds"]            = "Afficher les chronos +2 / +3",
    ["Show key thresholds tip"] =
        "Deux temps ajoutés à droite du chrono du jeu : ce qu'il reste avant de perdre +3, en or, "
        .. "puis avant de perdre +2, en gris. Plus un repère sur la barre à chaque palier. Un "
        .. "palier perdu retire son nombre.",
    ["Show death time"]                = "Afficher le coût des morts",
    ["Show death time tip"] =
        "Les secondes que vos morts ont ajoutées, en rouge et en petit, entre le niveau de la clé "
        .. "et les affixes. Le jeu les compte et ne montre ce nombre que dans une infobulle.",
    ["Timer preview"]                  = "Mode aperçu",
    ["Timer preview tip"] =
        "Affiche le chrono du jeu hors donjon, sur une clé d'exemple avec des boss et un décompte "
        .. "de troupes d'exemple, pour voir ce que ça donne. Éteignez les options une à une pour "
        .. "voir le suivi tel que le jeu le dessine.",
    ["Preview dungeon"]                = "Donjon d'exemple",
    ["Preview boss"]                   = "Boss d'exemple %d",
    ["Preview forces"]                 = "Forces ennemies",

    -- Module Windows
    ["Game windows"]                   = "Fenêtres du jeu",
    ["Moving"]                         = "Déplacement",
    ["Move windows"]                   = "Permettre le déplacement des fenêtres du jeu",
    ["Move windows tip"] =
        "Faites glisser une fenêtre du jeu : elle reste où vous la posez, "
        .. "d'une session à l'autre. Seules les fenêtres qui reçoivent déjà "
        .. "la souris peuvent être prises.",
    ["Move modifier"]                  = "Déplacer avec",
    ["Move modifier tip"] =
        "Touche à maintenir pour faire glisser une fenêtre. Sans touche, "
        .. "un glisser n'importe où dans le corps d'une fenêtre la déplace.",
    ["No modifier"]                    = "Aucune touche",
    ["Size"]                           = "Taille",
    ["Scale windows"]                  = "Redimensionner avec Ctrl + Molette",
    ["Scale windows tip"] =
        "Maintenez Ctrl et tournez la molette au-dessus d'une fenêtre pour "
        .. "l'agrandir ou la réduire. La taille est mémorisée comme la position.",
    ["Loot roll window"]               = "Fenêtre de butin",
    ["Loot roll"]                      = "Jet de butin",
    ["Move loot roll window"]          = "Choisir où apparaissent les jets de butin",
    ["Move loot roll window tip"] =
        "La fenêtre Besoin / Cupidité / Passe se pose où vous voulez, au lieu de "
        .. "s'empiler au-dessus des barres d'action. Rien ne bouge tant que vous "
        .. "n'avez pas posé l'aperçu ci-dessous.",
    ["Loot roll preview"]              = "Afficher l'aperçu",
    ["Loot roll preview tip"] =
        "Affiche un cadre vide, exactement de la taille d'un jet de butin. "
        .. "Faites-le glisser où vous voulez voir les jets, tirez son coin bas-droit "
        .. "pour les redimensionner, puis décochez.",
    ["Lock loot roll window"]          = "Verrouiller la position",
    ["Lock loot roll window tip"] =
        "L'aperçu refuse d'être déplacé et range sa poignée. La position et la "
        .. "taille déjà choisies, elles, restent.",
    ["Reset"]                          = "Réinitialiser",
    ["Reset window layout"]            = "Tout remettre en place",
    ["Reset window layout tip"] =
        "Renvoie chaque fenêtre là où Blizzard la met. %d déplacée(s) en ce moment.",
    ["Reset windows confirm"] =
        "Remettre chaque fenêtre à sa position et à sa taille d'origine ?",
    ["Window layout reset"]            = "Toutes les fenêtres ont retrouvé leur place.",

    -- Module Nameplates
    -- « Barres d'infos » et non « barres de nom » : c'est le nom que le client
    -- français donne lui-même à ces plaques. Une page se cherche sous le nom que
    -- le joueur a sous les yeux dans les options du jeu, pas sous la traduction
    -- littérale de son nom anglais.
    -- La mention « en développement » est dans le nom de la page et non dans un
    -- avertissement sous elle : c'est avant d'y entrer qu'elle sert, pas après.
    ["Nameplates"]                     = "Barres d'infos",

    ["Blizzard settings"]              = "Paramètres Blizzard",
    ["Blizzard settings notice"] =
        "Recopie exacte des paramètres Blizzard, pour ne pas avoir à faire des "
        .. "allers-retours dans les menus.",
    ["OneUI options"]             = "Options OneUI",
    -- Les deux notes rouges sont un **couple** : même corps, même couleur, et
    -- une longueur voisine. L'une plus longue que l'autre se lit comme plus
    -- grosse, alors que rien ne les distingue.
    ["OneUI options notice"] =
        "Réglages en plus que le jeu ne propose pas, et qui grisent d'eux-mêmes "
        .. "les paramètres Blizzard dont ils prennent la main.",
    ["Cannot change in combat"]        = "Le jeu refuse ce changement pendant le combat.",

    ["Always show nameplates"]         = "Toujours afficher les barres d'infos",
    ["Always show nameplates tip"] =
        "Garde les barres d'infos affichées au lieu de ne les montrer qu'en combat.",
    ["Enemy nameplates"]               = "Unités ennemies",
    ["Enemy nameplates tip"]           = "Barres d'infos sur les unités hostiles.",
    ["Enemy minions"]                  = "Serviteurs ennemis",
    ["Enemy minions tip"]              = "Familiers, gardiens et totems du camp adverse.",
    ["Enemy minor units"]              = "Unités mineures ennemies",
    ["Enemy minor units tip"]          = "Bestioles et autres unités sans presque aucun point de vie.",
    -- Section « Unités adverses » (moitié OneUI). Chaque infobulle donne un
    -- **exemple**, parce que « serviteur », « gardien » et « unité mineure » sont
    -- le vocabulaire du moteur, pas celui du joueur : personne ne sait de tête
    -- de quel côté tombe une gargouille.
    ["Enemy units section"]            = "Unités adverses",
    ["Tune enemy units"]               = "Régler les unités adverses",
    ["Tune enemy units tip"] =
        "Décide quelles unités adverses portent une barre d'infos, séparément "
        .. "dehors, en instance PvE et en instance PvP. Le jeu n'a qu'un seul "
        .. "jeu de réglages pour les trois ; c'est tout ce que cette section ajoute.\n\n"
        .. "En l'allumant, les cases ci-dessous prennent l'état où le jeu est en "
        .. "ce moment : rien ne change à l'écran tant que vous n'y touchez pas. "
        .. "Les trois lignes correspondantes de la moitié Blizzard se grisent, "
        .. "puisque c'est ici qu'elles se règlent désormais.",
    ["Open world"]                     = "Monde ouvert",
    ["PvE instances"]                   = "Instances PvE",
    ["PvP instances"]                   = "Instances PvP",
    ["Enemy minor units example"] =
        "Les créatures à qui le jeu ne donne presque aucun point de vie. "
        .. "Exemple : les rats et les poules d'une ville, les insectes d'une "
        .. "zone, et les petites invocations que certains boss lâchent en nombre.",
    ["Enemy pets"]                     = "Familiers adverses",
    ["Enemy pets example"] =
        "Les familiers de joueurs seulement, à distinguer des invocations "
        .. "temporaires. Exemple : le chien d'un chasseur, le démon permanent "
        .. "d'un démoniste, l'élémentaire d'un mage.",
    ["Enemy guardians"]                = "Gardiens adverses",
    ["Enemy guardians example"] =
        "Les invocations qui ne sont pas des familiers : elles agissent seules "
        .. "et disparaissent. Exemple : la gargouille d'un chevalier de la mort, "
        .. "les arbres d'un druide, l'élémentaire de feu d'un chaman.",
    ["Enemy totems"]                   = "Totems adverses",
    ["Enemy totems example"] =
        "Les totems posés au sol, à tuer ou à contourner. Exemple : le totem de "
        .. "tremblement de terre d'un chaman, le totem de guerre, la tourelle "
        .. "d'un chasseur.",
    ["Enemy units taken over"] =
        "OneUI décide de cette ligne, séparément pour chacun des trois "
        .. "contextes. Les deux premières sont posées une fois pour "
        .. "toutes — le camp adverse s'affiche, et ce qu'il invoque ne passe "
        .. "plus par « Serviteurs » —, les familles se cochent à droite. "
        .. "Décochez « Régler les unités adverses » pour tout récupérer tel que "
        .. "c'était.",

    ["Friendly player nameplates"]     = "Personnages-joueurs alliés",
    ["Friendly player nameplates tip"] = "Barres d'infos sur les joueurs de votre camp.",
    ["Friendly NPC nameplates"]        = "PNJ amicaux",
    ["Friendly NPC nameplates tip"] =
        "Barres d'infos sur les donneurs de quête, les marchands et les autres PNJ amicaux.",
    ["Nameplate distance"]             = "Distance",
    ["Nameplate distance tip"]         = "Jusqu'où une barre d'infos est encore dessinée, en mètres.",
    ["Vertical overlap"]               = "Espacement vertical",
    ["Horizontal overlap"]             = "Espacement horizontal",
    ["Overlap tip"] =
        "Place que chaque barre d'infos garde autour d'elle avant que le jeu ne "
        .. "pousse la suivante. Plus haut les écarte, plus bas les resserre.",

    ["Nameplate style"]                = "Style",
    ["Nameplate style tip"] =
        "L'allure générale que le jeu donne à ses barres d'infos. Même liste que "
        .. "dans le menu du jeu, et même réglage.",
    ["Style modern"]                   = "Moderne",
    ["Style thin"]                     = "Barres fines",
    ["Style block"]                    = "Barres en bloc",
    ["Style health focus"]             = "Barre de vie large",
    ["Style cast focus"]               = "Sorts en bloc",
    ["Style legacy"]                   = "Rouge traditionnel",

    ["Stacking"]                       = "Superposition",
    ["Stacking tip"] =
        "Des barres d'infos superposées ne se recouvrent jamais ; sans "
        .. "superposition, chacune reste au-dessus de l'unité à qui elle appartient.",
    ["Stack enemy nameplates"]         = "Unités ennemies",
    ["Stack friendly nameplates"]      = "Unités amicales",
    ["Health bar info"]                = "Informations de barre de vie",
    ["Health bar info tip"]            = "Ce que le jeu écrit sur la barre de vie d'une barre d'infos.",
    ["Health percentage"]              = "Pourcentage de points de vie",
    ["Health value"]                   = "Points de vie",
    ["Rarity icon"]                    = "Icône de rareté",
    ["Cast bar info"]                  = "Informations de barre de sorts",
    ["Cast bar info tip"]              = "Ce que le jeu écrit sur la barre de sorts d'une barre d'infos.",
    ["Spell name"]                     = "Nom du sort",
    ["Spell icon"]                     = "Icône du sort",
    ["Spell target"]                   = "Cible du sort",
    ["Highlight important casts"]      = "Mettre en avant les sorts importants",
    ["Highlight casts on you"]         = "Mettre en avant les sorts qui vous visent",

    ["Threat display"]                 = "Affichage de menace",
    ["Threat display tip"] =
        "La façon dont le jeu montre lui-même la menace. Indépendant des couleurs "
        .. "de menace de l'addon.",
    ["Threat progressive"]             = "Progressive",
    ["Threat flash"]                   = "Clignotement",
    ["Threat health bar color"]        = "Couleur de la barre de vie",

    ["Enemy NPC auras"]                = "Auras des PNJ adversaires",
    ["Enemy player auras"]             = "Auras des joueurs adverses",
    ["Friendly player auras"]          = "Auras des joueurs alliés",
    ["Health bar size"]                = "Barre de vie",
    ["Cast bar size"]                  = "Barre des sorts",
    -- Deux aperçus, un par section. Chacun ne montre que ce que sa section
    -- règle : l'aperçu général montrait tout, et on l'allumait pour une barre
    -- de sorts en récoltant un crâne sur chaque plaque.
    ["Preview cast bar"]               = "Aperçu de la barre de sorts",
    ["Preview cast bar tip"] =
        "Une barre de sorts ne se montre que pendant une incantation : elle ne "
        .. "se règle donc pas en l'attendant. Cet aperçu maintient la vraie "
        .. "barre affichée et en cours sur chaque plaque — c'est celle que vous "
        .. "aurez, à sa place et à sa taille, rien n'est imité. Pensez à "
        .. "l'éteindre.",
    ["Preview marker"]                 = "Aperçu de la marque",
    ["Preview marker tip"] =
        "Pose un crâne d'exemple sur chaque plaque, pour régler la taille et "
        .. "le décalage sans attendre qu'un chef de groupe marque une cible. "
        .. "Pensez à l'éteindre.",
    ["Sample cast"]                    = "Incantation",
    ["Cast text size"]                 = "Taille du texte des sorts",
    ["Cast text size tip"] =
        "Distincte du texte ci-dessus, parce que le jeu lui-même écrit plus petit "
        .. "sur une barre de sorts que sur une barre de vie.",
    ["Taken over by the addon"] =
        "OneUI règle la taille en pixels. Éteignez-le pour récupérer ce "
        .. "réglage.",

    ["Threat taken over"] =
        "OneUI colore déjà la barre selon la menace. Décochez « Colorier "
        .. "selon la menace », à droite, pour rendre la main au jeu.",
    ["Name diagnostic"]                = "Diagnostic des noms :",
    ["Sheet diagnostic"]               = "Diagnostic de la fiche :",
    ["Sheet diagnostic unavailable"]   = "Le module Fiche de personnage ne tourne pas.",
    ["No enchantable slot"]            = "Aucun emplacement enchantable ne porte d'objet.",

    ["Auras paused"]                   = "En pause, le temps de régler la taille et les décalages.",
    ["Auras tip"]                      = "Les auras que le jeu affiche au-dessus de ces barres d'infos.",
    ["Buffs"]                          = "Améliorations",
    ["Debuffs"]                        = "Affaiblissements",
    ["Crowd control"]                  = "Contrôle de foule",
    ["Loss of control"]                = "Perte de contrôle",
    ["Nameplate size"]                 = "Taille des barres de nom",
    ["Nameplate size tip"] =
        "Le réglage de taille du jeu, en cinq crans. « Régler la taille », à "
        .. "droite, le pousse à 5 et le verrouille : la largeur et la hauteur en "
        .. "pixels ont besoin de la plus grande boîte que le jeu sache faire pour "
        .. "disposer de toute leur course. L'éteindre rend ce réglage tel qu'il "
        .. "était.",
    ["Tune overlap"]                   = "Régler la superposition",
    ["Tune overlap tip"] =
        "La place que chaque barre d'infos garde avant que le jeu ne pousse la "
        .. "voisine. Le jeu réécrit ces deux valeurs de lui-même chaque fois "
        .. "qu'il refait ses plaques — d'où l'interrupteur : tant qu'il est "
        .. "allumé, l'addon repose les vôtres derrière lui.",
    ["Simplified taken by names only"] =
        "« Afficher uniquement le nom pour les alliés » fait déjà cela : tant "
        .. "qu'elle est cochée, cette case n'a plus rien à décider.",
    ["Debuff spacing"]                 = "Espacement des affaiblissements",
    ["Debuff spacing tip"] =
        "Écart vertical seulement, entre la rangée d'affaiblissements et ce qui "
        .. "est au-dessus. S'applique aux trois rangées, pas seulement à la "
        .. "dernière.",

    ["Simplified nameplates"]          = "Barres d'infos simplifiées",
    -- Une seule infobulle pour les quatre cases : elles font la même chose sur
    -- quatre familles d'unités. Elle disait « affichée sous forme de nom seul »,
    -- ce qui est le réglage d'à côté — celui-ci ne laisse pas le nom, il ne
    -- laisse *rien*.
    ["Simplified nameplates tip"] =
        "Réduit la barre d'infos de ces unités à une barre nue : ni nom, ni "
        .. "chiffres, ni icônes. À ne pas confondre avec le mode « nom seul » "
        .. "des joueurs alliés, qui garde le nom et retire la barre.",
    ["Minions"]                        = "Serviteurs",
    ["Minor units"]                    = "Unités mineures",
    ["Friendly players"]               = "Joueurs alliés",
    ["Friendly NPCs"]                  = "PNJ amicaux",
    ["Show off-screen nameplates"]     = "Unités hors écran",
    ["Show off-screen nameplates tip"] =
        "Définit si les barres d'infos des unités hors écran sont affichées.",
    ["Friendly minions"]               = "Serviteurs alliés",
    ["Friendly minions tip"] =
        "Familiers, gardiens et totems appartenant aux joueurs de votre camp.",

    ["Resize cast bar"]                = "Régler la taille de la barre de sorts",
    ["Resize cast bar tip"] =
        "Même traitement que la barre de vie, sur son propre interrupteur : "
        .. "l'éteindre rend la barre de sorts sans toucher au reste.",
    ["Cast bar height"]                = "Hauteur de la barre de sorts",
    ["Cast bar height tip"] =
        "Épaisseur de la barre de sorts. Le jeu la fait plus fine que la barre de vie.",

    ["Flat target size"]               = "Ne pas grossir la cible",
    ["Resize ally names"]              = "Agrandir le nom des alliés",
    ["Resize ally names tip"] =
        "Donne au nom des joueurs alliés la taille ci-dessous. Ne veut dire quelque chose que "
        .. "tant que le jeu remplace leur barre d'infos par leur seul nom — cette case est la "
        .. "sienne, juste au-dessus.",
    ["Ally name size"]                 = "Taille du nom allié",
    ["Ally name size tip"]             = "Corps du nom lui-même, en pixels.",
    ["Needs allied names only"] =
        "Cochez d'abord la case « nom des alliés seulement » du jeu : sans elle, le nom est une "
        .. "ligne d'une barre d'infos complète, et c'est la taille au-dessus qui le règle.",
    ["Flat target size tip"] =
        "Le jeu grossit la barre d'infos de votre cible pour la distinguer "
        .. "des autres. Cochée, elle garde la taille de ses voisines — et "
        .. "c'est ce qui rend la vôtre exacte : ce grossissement passe "
        .. "par-dessus tout le reste, y compris une taille réglée au pixel "
        .. "près. Le réglage du jeu est rendu tel qu'il était en décochant.",
    ["Resize nameplates"]              = "Régler la taille",
    ["Resize nameplates tip"] =
        "Fixe la taille des barres d'infos en pixels tant que c'est allumé, et "
        .. "les rend au jeu quand on l'éteint.",
    ["Nameplate width"]                = "Largeur",
    ["Nameplate width tip"] =
        "Largeur de la plaque. La barre de vie s'étire pour la remplir. Le jeu "
        .. "utilise 128.",
    ["Nameplate text size"]            = "Taille du texte",
    ["Nameplate text size tip"] =
        "Le nom, le niveau, les points de vie, leur pourcentage et le sort en "
        .. "cours, d'un seul coup. La police et son contour ne sont pas touchés — "
        .. "seul le corps change.",
    ["Nameplate height"]               = "Hauteur de la barre",
    ["Nameplate height tip"] =
        "Épaisseur de la barre de vie. Le jeu utilise 11. Le nom et les icônes "
        .. "gardent leur taille — ils ne font pas partie de la barre.",

    ["Set the bar texture"]            = "Régler la texture des barres",
    ["Set the bar texture tip"] =
        "Remplace le remplissage des barres de vie adverses. La cible et les "
        .. "autres ont chacune leur choix ci-dessous. En l'éteignant, chaque "
        .. "barre retrouve son image.",
    ["Others bar texture"]             = "Les autres — texture",
    ["Others bar texture tip"]         = "Remplissage des plaques de ce que vous ne ciblez pas.",
    ["Target bar texture"]             = "Cible — texture",
    ["Target bar texture tip"]         = "Remplissage de la plaque de votre cible.",
    ["Texture vivid"]                  = "Couleur vive",
    ["Texture standard"]               = "Couleur standard",

    ["Raid marker"]                    = "Marque de cible",
    ["Place raid marker"]              = "Placer le marqueur soi-même",
    ["Place raid marker tip"] =
        "Pose l'icône de ciblage sur le coin haut-droit de la barre de vie, à la "
        .. "taille et au décalage choisis.",
    ["Marker size"]                    = "Taille du marqueur",
    ["Marker size tip"]                = "Côté de l'icône, en pixels.",
    ["Marker offset X"]                = "Décalage du marqueur, horizontal",
    ["Marker offset Y"]                = "Décalage du marqueur, vertical",
    ["Marker offset tip"] =
        "Écart au coin haut-droit de la barre de vie. À zéro, l'icône est centrée "
        .. "sur ce coin.",

    ["Tune visibility"]                = "Régler l'opacité",
    ["Tune visibility tip"] =
        "Décide de la visibilité de chaque barre de nom tant que c'est allumé, "
        .. "et rend les plaques au jeu quand on l'éteint.",
    ["Target opacity"]                 = "Cible — opacité",
    ["Target opacity tip"]             = "À quel point la plaque de votre cible est visible.",
    ["Others opacity"]                 = "Les autres — opacité",
    ["Others opacity tip"]             = "À quel point les plaques de ce que vous ne ciblez pas sont visibles.",
    ["Occluded opacity"]               = "Hors de vue — opacité",
    ["Occluded opacity tip"] =
        "À quel point une plaque est visible quand son porteur est derrière un "
        .. "mur ou un pilier.",

    ["Nameplate colors"]               = "Couleurs des barres d'infos",
    ["PvP class colors"]               = "Couleurs de classe sur les joueurs adverses",
    ["PvP class colors tip"] =
        "La barre de vie d'un joueur adverse prend la couleur de sa classe, où "
        .. "que vous le croisiez — arène et champ de bataille compris. C'est le "
        .. "jeu qui peint : le réglage est le sien, repris ici. Les joueurs "
        .. "alliés ont leur propre case juste en dessous.",
    ["Ally class colors"]              = "Couleurs de classe sur les joueurs alliés",
    ["Ally class colors tip"] =
        "La barre de vie d'un joueur allié prend la couleur de sa classe. C'est "
        .. "le jeu qui peint : le réglage est le sien, repris ici. En donjon et "
        .. "en raid, il réduit les plaques alliées au nom seul — c'est alors la "
        .. "case des noms qui parle.",
    ["Color enemies by kind"]          = "Colorier les adversaires par nature",
    ["Color enemies by kind tip"] =
        "La rareté d'abord, ce que fait la créature ensuite : un rare qui incante "
        .. "reste colorié en rare.",
    ["NPC colors scope"]               = "Où l'appliquer",
    ["NPC colors scope tip"] =
        "Partout, ou seulement en donjon et en raid — dehors, les couleurs du "
        .. "jeu reprennent la main sans rien décocher.",
    ["Everywhere"]                     = "Partout",
    ["Instances only"]                 = "En instance uniquement",
    ["Boss color"]                     = "Boss",
    ["Boss color tip"] =
        "Boss de zone, et toute élite à deux niveaux ou plus au-dessus de vous.",
    ["Miniboss color"]                 = "Miniboss",
    ["Miniboss color tip"]             = "Une élite à exactement un niveau au-dessus de vous.",
    ["Caster color"]                   = "Élite caster",
    ["Caster color tip"] =
        "Le trash de donjon et de raid qui incante. Seules les élites sont "
        .. "classées ainsi : dehors, la classe d'une créature ne veut rien dire.",
    ["Melee color"]                    = "Élite mêlée",
    ["Melee color tip"]                = "Le trash de donjon et de raid qui n'incante pas.",
    ["Rare color"]                     = "Rare",
    ["Rare color tip"]                 = "Dragon argenté, sans le liseré d'élite.",
    ["Rare elite color"]               = "Rare-élite",
    ["Rare elite color tip"]           = "Dragon argenté avec le liseré d'élite.",


    ["Color by threat"]                = "Colorier selon la menace",
    ["Color by threat tip"] =
        "Passe la barre à la couleur d'alerte dès que l'aggro bouge vers la "
        .. "mauvaise personne — perdue si vous êtes tank, prise si vous ne "
        .. "l'êtes pas.",
    ["Threat shifting"]                = "Aggro en train de basculer (selon le rôle)",
    ["Threat shifting tip"] =
        "Tank : elle vous échappe, ou vous la reprenez sans l'avoir assurée. "
        .. "DPS ou soigneur : vous montez et allez la prendre.",
    ["Threat wrong"]                   = "Aggro prise ou perdue (selon le rôle)",
    ["Threat wrong tip"] =
        "Tank : vous l'avez perdue. DPS ou soigneur : vous l'avez prise.",

    ["Allied names only"]              = "Afficher uniquement le nom pour les alliés",
    ["Allied names only tip"] =
        "Les joueurs alliés n'ont qu'un nom, sans barre de vie. La leur est déjà "
        .. "sur les cadres de groupe.",
    ["Ally name class colors"]         = "Utiliser la couleur de classe pour le nom",
    ["Ally name class colors tip"] =
        "Le nom d'un joueur allié prend la couleur de sa classe au lieu du "
        .. "blanc — partout, donjon et raid compris, et y compris en mode « le "
        .. "nom seul », où il ne reste que lui.",
    ["Ally realm name"]                = "Afficher le nom du royaume",
    ["Ally realm name tip"] =
        "Les joueurs alliés d'un autre royaume le portent à la suite de leur "
        .. "nom. Décochée, seul le nom reste.",
    ["Aura scale"]                     = "Taille des auras",
    ["Aura scale tip"] =
        "Taille des icônes d'aura, en pourcentage de celle du jeu.",

    -- Diagnostic `/oui auras` : les libellés de prose seulement — les noms de
    -- filtres et de champs sont ceux de l'API, ils ne se traduisent pas.
    ["Aura diagnostic"]                = "Diagnostic des barres d'infos — plaque de la cible",
    ["Aura diagnostic needs target"] =
        "Ciblez d'abord quelque chose : le diagnostic lit la plaque de la cible.",
    ["No nameplate for target"]        = "La cible n'a pas de plaque à l'écran.",
    ["Nameplate forbidden"] =
        "Le jeu déclare cette plaque interdite : il protège l'identité de "
        .. "l'unité, et rien de ce que l'addon poserait dessus ne prendrait. "
        .. "Couleurs, tailles et marqueurs sont les siens ici.",
    ["Refused"]                        = "refusé",
    ["Secret"]                         = "secret",
    ["Control"]                        = "témoin",
    ["Tokens"]                         = "jetons",
    ["Aura diagnostic unavailable"]    = "Le module Barres d'infos n'est pas actif.",

    -- Diagnostic `/oui glow` : la prose seulement — les noms de textures sont
    -- ceux du client, ils ne se traduisent pas.
    ["Glow diagnostic"] =
        "Diagnostic du mode sombre : survolez le bouton maintenant. Ses textures "
        .. "s'écrivent dans trois secondes, et celles que l'addon a assombries sont "
        .. "signalées.",
    ["Glow diagnostic nothing"]        = "Il n'y avait rien sous le curseur.",
    ["Glow diagnostic darkened"]       = "assombrie par l'addon",

    -- Ressource de classe (Modules/ClassResource.lua)
    ["Class resource"]                 = "Ressource de classe",
    ["Show resource bar"]              = "Afficher la ressource de classe",
    ["Show resource bar tip"] =
        "Ajoute une rangée de cases que vous placez vous-même. Elle ne remplace rien : le "
        .. "jeu continue d'afficher sa propre ressource sous le personnage.",
    ["Resource preview"]               = "Aperçu",
    ["Resource preview tip"] =
        "Remplit la rangée toute seule, case après case : vous la placez et vous voyez le "
        .. "changement de teinte se produire, sans attendre un combat.",
    ["Lock resource bar"]              = "Verrouiller la position",
    ["Lock resource bar tip"]          = "La rangée ne se déplace plus à la souris.",

    ["Resource shape"]                 = "Forme",
    ["Resource cell width"]            = "Largeur d'une case",
    ["Resource cell width tip"]        = "Largeur d'une seule case.",
    ["Resource cell height"]           = "Hauteur d'une case",
    ["Resource cell height tip"]       = "Hauteur d'une seule case.",
    ["Resource cell gap"]              = "Écart entre les cases",
    ["Resource cell gap tip"] =
        "Espace entre deux cases. À zéro elles se touchent, séparées par leur seul liseré.",
    ["Resource cell count"]            = "Nombre de cases",
    ["Resource cell count tip"] =
        "Limite la rangée à X cases avant qu'elle ne reparte au début. Zéro ne la limite "
        .. "pas.\n\n"
        .. "Voleur : à 6 points de combo avec une limite à 10, la rangée ne montre pas dix "
        .. "cases — la limite plafonne, elle n'ajoute rien.\n\n"
        .. "Chaman Amélioration : à 10 cumuls d'Arme-tempête avec une limite à 5, la rangée "
        .. "repart de zéro au 6e cumul.\n\n"
        .. "Le but est d'éviter une rangée de dix petites cases quand deux fois cinq "
        .. "grandes se lisent mieux.",
    ["Resource count"]                 = "Afficher le nombre",
    ["Resource count tip"]             = "Écrit le compte courant au milieu de la rangée.",
    ["Hide empty resource"]            = "Masquer quand c'est vide",
    ["Hide empty resource tip"] =
        "La rangée disparaît tant que vous n'avez rien et revient au premier point. "
        .. "L'aperçu la garde visible dans tous les cas.",

    ["Resource colours"]               = "Couleurs",
    ["Resource colour source"]         = "Couleur des cases pleines",
    ["Resource colour source tip"]     = "D'où vient la teinte d'une case pleine.",
    ["Game resource colour"]           = "Celle du jeu",
    ["Class colour"]                   = "Celle de la classe",
    ["Custom colour"]                  = "La vôtre",
    ["Resource fill colour"]           = "Teinte choisie",
    ["Resource fill colour tip"]       = "Couleur d'une case pleine.",
    ["Resource fill colour needs custom"] =
        "Utilisée seulement quand la couleur des cases pleines est « La vôtre ».",
    ["Resource threshold"]             = "Changer de couleur à partir de",
    ["Resource threshold tip"] =
        "À partir de ce nombre de points, toute la rangée prend la teinte ci-dessous. "
        .. "Zéro éteint le mécanisme.",
    ["Resource threshold colour"]      = "Couleur au-delà du palier",
    ["Resource threshold colour tip"] =
        "Teinte que prend la rangée une fois le nombre correspondant atteint.",
    ["Resource threshold 2"]           = "Deuxième palier à partir de",
    ["Resource threshold 2 tip"] =
        "Un second changement de couleur, plus haut que le premier. C'est toujours le "
        .. "palier le plus haut atteint qui l'emporte : il écrase celui du dessus.",
    ["Resource threshold colour 2"]    = "Couleur du deuxième palier",
    ["Resource threshold 3"]           = "Troisième palier à partir de",
    ["Resource threshold 3 tip"] =
        "Le dernier changement de couleur. Comme les précédents, il écrase ceux qui sont "
        .. "en dessous de lui.",
    ["Resource threshold colour 3"]    = "Couleur du troisième palier",
    ["Resource threshold needs previous"] =
        "Posez d'abord le palier du dessus.",
    ["Resource threshold glow"]        = "Afficher un effet brillant",
    ["Resource threshold glow tip"] =
        "Pose sur les cases pleines la lueur que le jeu met sur un bouton d'action quand "
        .. "un sort devient utilisable — la même exactement. Elle a son propre seuil et "
        .. "ne suit aucun palier de couleur.",
    ["Resource glow threshold"]        = "Effet brillant à partir de",
    ["Resource glow threshold tip"] =
        "Nombre de points à partir duquel les cases brillent.",
    ["Resource threshold colour needs threshold"] =
        "Choisissez d'abord un palier.",

    -- =====================================================================
    --  Métiers — l'avis de suivi de minicarte manquant
    -- =====================================================================
    ["Professions"]                    = "Métiers",
    ["Gathering"]                      = "Récolte",
    ["Missing tracking"]               = "Prévenir quand un suivi de récolte est éteint",
    ["Missing tracking tip"] =
        "Affiche un petit cadre portant l'icône de chaque suivi de récolte que vous avez "
        .. "et qui n'est pas coché dans le menu de la minicarte — une icône, ou deux. "
        .. "Cliquer une icône la coche : rien n'est coché à votre place, le cadre dit ce "
        .. "qui est éteint et vous décidez.",
    ["Missing tracking preview"]       = "Aperçu",
    ["Missing tracking preview tip"] =
        "Affiche le cadre quel que soit l'état des suivis, pour le placer tout de suite. "
        .. "Toujours muet, en revanche, sur un métier que vous n'avez pas.",
    ["Lock missing tracking"]          = "Verrouiller la position",
    ["Lock missing tracking tip"] =
        "Fige le cadre où il est et range sa poignée. Faites-le glisser pour le "
        .. "déplacer, tirez son coin bas-droit pour le redimensionner.",
    ["Hide missing tracking in battlegrounds"] = "Masquer en champ de bataille",
    ["Hide missing tracking in battlegrounds tip"] =
        "Aucun nœud ne compte en champ de bataille : le cadre y reste caché, et revient "
        .. "à la sortie. L'aperçu, lui, l'affiche quand même.",
    ["Hide missing tracking when dead"] = "Masquer quand on est mort",
    ["Hide missing tracking when dead tip"] =
        "Mort ou fantôme, le cadre reste caché, et revient une fois ressuscité. L'aperçu, lui, "
        .. "l'affiche quand même.",
    -- Mot pour mot ce que le menu de suivi de la minicarte affiche : c'est là
    -- qu'il faudra aller si l'on préfère cocher soi-même, et un titre qui
    -- nommerait autrement ce qu'on cherche ferait chercher.
    ["Herb tracking off"]              = "Recherche de plantes désactivée",
    ["Mineral tracking off"]           = "Recherche de minerais désactivée",
    ["Turn tracking on tip"] =
        "Cliquez sur cette icône pour cocher le suivi dans le menu de la minicarte, "
        .. "sans avoir à l'ouvrir.",

    -- =====================================================================
    --  Temps de fabrication (page Métiers)
    -- =====================================================================
    -- « Fabrication », et non « Métiers » : la page des métiers existe
    -- maintenant pour elle-même, et deux intitulés identiques dans la barre
    -- latérale et dans une page feraient chercher deux fois.
    ["Crafting"]                       = "Fabrication",
    ["Time remaining"]                 = "Temps restant",

    ["Craft timer"]                    = "Temps de craft restant",
    ["Craft timer tip"] =
        "Affiche le temps restant d'un lot de craft, dans un petit cadre déplaçable. "
        .. "Rien n'est deviné ici : le jeu publie le début et la fin de chaque "
        .. "incantation de métier, et la taille du lot est connue au moment où l'on clique "
        .. "sur « Tout créer » — le décompte est donc exact dès le premier objet.",
    ["Craft timer preview"]            = "Aperçu",
    ["Craft timer preview tip"] =
        "Montre le cadre avec un temps d'exemple, pour le placer sans rien fabriquer.",
    ["Lock craft timer"]               = "Verrouiller la position",
    ["Lock craft timer tip"] =
        "Fige le cadre où il est et range sa poignée. Glissez le cadre pour le déplacer, "
        .. "son coin bas-droit pour le redimensionner.",
    ["Profession cooldowns"]           = "Recharges",
    ["Show profession cooldowns"]      = "Afficher les recharges de métier",
    ["Show profession cooldowns tip"] =
        "Une icône à l'écran pour chaque longue recharge que vous connaissez (transmutations, "
        .. "étoffe lunaire, salière), avec « Disponible » en vert ou le temps restant.",
    ["Profession cooldowns preview"]   = "Aperçu",
    ["Profession cooldowns preview tip"] =
        "Montre une seule recharge avec un temps d'exemple pour placer le cadre, même si "
        .. "ce personnage n'en a aucune.",
    ["Lock profession cooldowns"]      = "Verrouiller les recharges",
    ["Lock profession cooldowns tip"] =
        "Fige le cadre où il est et range sa poignée. Glissez le cadre pour le déplacer, "
        .. "son coin bas-droit pour le redimensionner.",
    ["Icon spacing"]                   = "Espacement",
    ["Icon spacing tip"]               = "L'écart entre deux icônes, en pixels.",
    ["Cooldown ready"]                 = "Disponible",
    ["Transmute cooldown"]             = "Transmutations",
    ["Mooncloth cooldown"]             = "Étoffe lunaire",
    ["Salt shaker cooldown"]           = "Salière",

    -- =====================================================================
    --  Outils — Notes
    -- =====================================================================
    ["Notes"]                          = "Notes",
    ["Notes description"] =
        "Vos propres notes, chacune dans son cadre à l'écran. Elles s'écrivent dans la fenêtre "
        .. "des notes, qu'ouvre aussi /oui notes, et sont partagées par tous vos personnages.",
    ["Open notes"]                     = "Fenêtre des notes",
    ["Open"]                           = "Ouvrir",
    ["Open notes tip"]                 = "Ouvre la fenêtre où l'on écrit et règle ses notes.",
    ["Empty note"]                     = "Note vide",
    ["Note number"]                    = "Note %d",
    ["New note"]                       = "Nouvelle note",
    ["Delete note confirm"]            = "Supprimer la note « %s » ? C'est définitif.",
    ["No note yet"]                    = "Aucune note pour l'instant. Cliquez sur « Nouvelle note ».",
    ["Note title"]                     = "Titre",
    ["Heading 1"]                      = "Titre 1",
    ["Heading 2"]                      = "Titre 2",
    ["Heading 3"]                      = "Titre 3",
    ["Bold"]                           = "Gras",
    ["Bold short"]                     = "G",
    ["Italic"]                         = "Italique",
    ["Italic short"]                   = "I",
    ["Strikethrough"]                  = "Barré",
    ["Strike short"]                   = "B",
    ["Bullet list"]                    = "Liste à puces",
    ["Numbered list"]                  = "Liste numérotée",
    ["Checklist"]                      = "Case à cocher",
    ["Weekly checklist"]               = "Case hebdomadaire",
    ["Weekly checkbox tip"] =
        "Case hebdomadaire : elle se décoche seule à la remise à zéro du mercredi.",
    ["Separator"]                      = "Séparateur",
    ["Text color"]                     = "Couleur du texte",
    ["Note syntax"]                    = "Écrit : %s",
    ["Note syntax help"] =
        "# Titre   ## Sous-titre   - puce   1. numérotée   [ ] tâche   **gras**   *italique*   "
        .. "~~barré~~   {rouge}couleur{/}   @[ ] hebdo   ---",
    ["Show on screen"]                 = "Afficher à l'écran",
    ["Show on screen tip"]             = "Montre cette note dans son propre cadre. Glissez le cadre pour le déplacer.",
    ["Lock note"]                      = "Verrouiller la position",
    ["Lock note tip"] =
        "Fige le cadre où il est et laisse passer les clics. Les cases à cocher restent cliquables.",
    ["Show on hover"]                  = "Afficher seulement au survol",
    ["Show on hover tip"] =
        "La note reste invisible tant que le curseur ne passe pas dessus. Le mode édition la montre toujours.",
    ["Edit note"]                      = "Éditer la note",
    ["Edit note tip"]                  = "Ouvre cette note dans la fenêtre des notes.",
    ["Collapse note"]                  = "Réduire",
    ["Collapse note tip"]              = "Réduit la note à un petit bandeau qui porte son nom.",
    ["Collapse buffs tip"]             =
        "Cache les icônes et ne garde qu'un bandeau. En combat, s'applique à la sortie.",
    ["Expand buffs tip"]               = "Montre de nouveau les icônes. En combat, s'applique à la sortie.",
    ["Expand note tip"]                = "Montre de nouveau toute la note.",
    ["Save"]                           = "Enregistrer",
    ["Discard"]                        = "Ne pas enregistrer",
    ["Note unsaved confirm"]           = "Enregistrer les modifications de « %s » ?",
    ["Black background"]               = "Fond et bordure",
    ["Black background tip"]           = "Pose la note sur un fond sombre avec une bordure, comme les autres cadres.",
    ["Background opacity"]             = "Opacité du fond",
    ["Background opacity tip"]         = "De 0 (transparent) à 1 (noir plein).",
    ["Note width"]                     = "Largeur",
    ["Note width tip"]                 = "Largeur du cadre, en pixels. Les lignes trop longues passent à la ligne.",

    -- =====================================================================
    --  Inutile mais indispensable — Emotes
    -- =====================================================================
    ["Useless but essential"]          = "Inutile mais indispensable",
    ["Emotes"]                         = "Emotes",
    ["Answer by yourself"]             = "Répondre tout seul",
    ["Say no to kiss"]                 = "Répondre /non à un baiser",
    ["Say no to kiss tip"] =
        "Quelqu'un vous envoie un baiser, vous déclinez — et c'est à lui que la "
        .. "réponse s'adresse. À chaque fois, quelle que soit la langue dans "
        .. "laquelle il joue.",
    ["Say no to hug"]                  = "Répondre /non à un câlin",
    ["Say no to hug tip"] =
        "Quelqu'un vous serre dans ses bras, vous déclinez — et c'est à lui que "
        .. "la réponse s'adresse. À chaque fois, quelle que soit la langue dans "
        .. "laquelle il joue.",

    -- **Ce ne sont pas des libellés, ce sont les formules qu'on reconnaît.**
    -- Voir le commentaire de `enUS.lua` : le client rédige la phrase dans sa
    -- langue, aucune API ne la publie, elle se traduit donc ici. Le fragment est
    -- cherché tel quel, sans casse, au milieu de la phrase entière.
    --
    -- Les deux sont des **relevés en jeu**, pas des traductions : le client
    -- écrit « Joséebovin vous envoie un baiser » et « Joséebovin vous serre dans
    -- ses bras. Gros câlin ! ». La première version d'ici disait « vous
    -- embrasse » et ne reconnaissait rien.
    --
    -- Le câlin est reconnu sur « dans ses bras », c'est-à-dire sur le complément
    -- et non sur le verbe. Le verbe est la partie qui bouge — accord, tournure
    -- réécrite d'une extension à l'autre — et il ne suffit pas à distinguer :
    -- « vous serre la main » est la poignée de main, un tout autre emote. Le
    -- complément, lui, ne désigne que le câlin.
    ["Kiss received"]                  = "vous envoie un baiser",
    ["Hug received"]                   = "dans ses bras",

    ["Emote watch"]                    = "Veille des emotes :",
    ["Emote seen"]                     = "emote :",
    ["Emote module unavailable"]       = "Le module Emotes ne tourne pas.",

    -- Contrôle « touche » des pages d'options
    ["Not bound"]                      = "Aucune touche",
    ["Press a key"]                    = "Appuyez sur une touche…",

    ["Fishing"]                        = "Pêche",
    ["Profession levels"]              = "Niveaux",
    ["Show profession levels"]         = "Afficher les niveaux de métier à l'écran",
    ["Show profession levels tip"] =
        "Écrit à l'écran chaque métier appris, avec votre niveau et le maximum de votre "
        .. "rang actuel. Faites-le glisser où vous voulez.",
    ["Lock profession levels"]         = "Verrouiller la position",
    ["Lock profession levels tip"] =
        "Le texte ne se déplace plus à la souris, et vos clics passent au travers.",
    ["Profession level"]               = "%s : %d",
    ["Fishing key"]                   = "Touche pour pêcher et ferrer",
    ["Fishing key tip"] =
        "Une touche lance la ligne, puis ferre le bouchon pendant la pêche. Clic gauche "
        .. "pour choisir une touche, clic droit pour la retirer.",
    ["Double right-click to fish"]     = "Double clic droit pour lancer",
    ["Double right-click to fish tip"] =
        "Un double clic droit rapide dans le monde lance la ligne. Pas sur un personnage "
        .. "survolé, ni pendant la pêche.",
    ["Fishing sound"]                  = "Entendre le bouchon",
    ["Fishing sound tip"] =
        "Pendant la pêche, les effets sonores passent au maximum, la musique et l'ambiance "
        .. "se taisent. Vos volumes reviennent quelques secondes après la dernière prise.",

    -- Module BuffTracker (Forever)
    ["Buff tracker"]                   = "Suivi des buffs",
    ["Buff tracker frame"]             = "Buffs perso",
    ["Buff tracker categories"]        = "Catégories à suivre",
    ["Buff tracker order"]             = "Ordre des icônes",
    ["Buff tracker timer size"]        = "Taille du minuteur",
    ["Buff tracker timer size tip"]    = "Taille du temps restant écrit sur les icônes grisées.",
    ["Buff tracker count size"]        = "Taille du compteur",
    ["Buff tracker count size tip"]    =
        "Taille du chiffre dans le coin des icônes : ce qu'il vous reste dans vos sacs.",
    ["Buff tracker order empty"]       = "Cochez quelque chose à suivre pour le ranger ici.",
    ["Move up"]                        = "Monter",
    ["Move down"]                      = "Descendre",
    ["Buff tracker show"]              = "Prévenir quand un buff perso manque",
    ["Buff tracker show tip"] =
        "Ce que vous pouvez vous mettre seul : une icône pour vos buffs de classe, qui montre "
        .. "le prochain qui manque, et une par catégorie suivie sans buff actif. Plus rien "
        .. "quand tout est couvert. Cochez plus bas les catégories à suivre.",
    ["Buff tracker next tip"]          = "Manque : %s. Cliquez pour le lancer ; le suivant vient après.",
    ["Buff tracker weapon tip"]        = "Manque : %s, sur la %s. Cliquez pour l'appliquer.",
    ["Buff tracker held tip"]          = "Actif : %s. Grisé avec le temps restant ; cliquez pour le relancer.",
    ["Buff tracker weapon held tip"]   = "Actif : %s. Grisé avec le temps restant.",
    ["Main hand"]                      = "main droite",
    ["Off hand"]                       = "main gauche",
    ["Buff tracker weapon choice"]     = "Buff d'arme attendu",
    ["Weapon main spec main hand"]     = "Spé principale, main droite",
    ["Weapon main spec off hand"]      = "Spé principale, main gauche",
    ["Weapon second spec main hand"]   = "Spé secondaire, main droite",
    ["Weapon second spec off hand"]    = "Spé secondaire, main gauche",
    ["Weapon choice tip"] =
        "L'enchantement ou le poison que l'icône demande sur cette main quand cette spé est "
        .. "active. « N'importe lequel » se contente de n'importe lequel de votre classe.",
    ["Weapon any"]                     = "N'importe lequel",
    ["Weapon rockbiter"]               = "Arme Croque-roc",
    ["Weapon flametongue"]             = "Arme Langue de feu",
    ["Weapon frostbrand"]              = "Arme de givre",
    ["Weapon windfury"]                = "Arme Furie-des-vents",
    ["Poison instant"]                 = "Poison instantané",
    ["Poison deadly"]                  = "Poison mortel",
    ["Poison crippling"]               = "Poison affaiblissant",
    ["Poison mind"]                    = "Poison de distraction mentale",
    ["Poison wound"]                   = "Poison douloureux",
    ["Buff tracker blessing"]          = "Bénédiction",
    ["Buff tracker aura"]              = "Aura",
    ["Buff tracker aspect"]            = "Aspect",
    ["Buff tracker armor"]             = "Armure",
    ["Frame scale"]                    = "Taille",
    ["Frame scale tip"] =
        "La taille du cadre, 1 étant la taille normale. La poignée dans son coin la change "
        .. "aussi ; ce chiffre permet de donner exactement la même taille à deux cadres.",

    -- Module Rogue (catégorie Classes)
    ["Rogue"]                          = "Voleur",
    ["Lockpicking"]                    = "Crochetage",
    ["Rogue only"]                     = "N'agit que sur un voleur qui connaît Crochetage.",
    ["Lockbox show"]                   = "Icône pour crocheter un coffret des sacs",
    ["Lockbox show tip"] =
        "Affiche une icône tant qu'un coffret verrouillé est dans vos sacs. Un clic lance "
        .. "Crochetage et l'applique au coffret.",
    ["Lockbox title"]                  = "Coffret verrouillé",
    ["Lockbox tip"]                    = "Cliquez pour le crocheter.",
    ["Icons per row"]                  = "Icônes par ligne",
    ["Icons per row tip"] =
        "Au-delà, les icônes passent à la ligne suivante. Zéro les garde toutes sur une ligne.",
    ["Growth direction"]               = "Sens d'agrandissement",
    ["Growth direction tip"] =
        "Le coin du cadre qui reste fixe quand des icônes s'ajoutent, et le sens dans lequel "
        .. "elles s'ajoutent.",
    ["Growth CENTER"]                  = "Depuis le centre",
    ["Growth RIGHT_DOWN"]              = "Vers la droite, puis vers le bas",
    ["Growth LEFT_DOWN"]               = "Vers la gauche, puis vers le bas",
    ["Growth RIGHT_UP"]                = "Vers la droite, puis vers le haut",
    ["Growth LEFT_UP"]                 = "Vers la gauche, puis vers le haut",
    ["Buff tracker preview"]           = "Aperçu",
    ["Buff tracker preview tip"]       = "Montre toutes les catégories suivies, pour placer le cadre.",
    ["Buff tracker lock"]              = "Verrouiller la position",
    ["Buff tracker lock tip"]          = "Le cadre ne se déplace plus à la souris.",
    ["Buff tracker category tip"]      =
        "Grisé avec le temps restant tant que le buff agit. Cliquez pour l'appliquer.",
    ["Buff tracker buff"]              = "Buffs de classe",
    ["Buff tracker camp"]              = "Buff de camp",
    ["Buff tracker weapon"]            = "Enchantement d'arme (huile d'enchanteur, pierre de forgeron)",
    ["Buff tracker food"]              = "Nourriture",
    ["Buff tracker flask"]             = "Flacons",
    ["Buff tracker flask option tip"]  =
        "Un seul flacon tient à la fois. L'icône montre combien vous en avez, grisée avec le temps "
        .. "restant tant que le flacon agit ; le clic le boit.",
    ["Flask Titans"]                   = "Flacon des Titans",
    ["Flask SupremePower"]             = "Flacon de pouvoir suprême",
    ["Flask DistilledWisdom"]          = "Flacon de sagesse distillée",
    ["Flask Chromatic"]                = "Flacon de résistance chromatique",
    ["Flask Petrification"]            = "Flacon de pétrification",
    ["Flask NaturalAccuracy"]          = "Flacon de justesse naturelle",
    ["Flask NaturalAggression"]        = "Flacon d'agressivité naturelle",
    ["Flask NaturalPrecision"]         = "Flacon de précision naturelle",
    ["Flask NaturalSwiftness"]         = "Flacon de célérité naturelle",
    ["Buff tracker elixir tip"]        =
        "Le chiffre dit combien vous en avez dans vos sacs. Grisé avec le temps restant tant que le "
        .. "buff agit. Cliquez pour boire le meilleur.",
    ["Buff tracker elixir option tip"] =
        "Affiche une icône avec le nombre dans vos sacs, grisée tant que le buff agit. "
        .. "Un rang inférieur compte aussi.",
    ["Buff tracker elixirs"]           = "Élixirs",
    ["Elixir group physical"]          = "Mêlée et distance",
    ["Elixir group spell"]             = "Sorts",
    ["Elixir group heal"]              = "Soins et mana",
    ["Elixir group defense"]           = "Défense",
    ["Elixir Mongoose"]                = "Élixir de la mangouste",
    ["Elixir Cunning"]                 = "Élixir de ruse",
    ["Elixir Strength"]                = "Élixir de Force supérieure",
    ["Elixir BruteForce"]              = "Élixir de force brute",
    ["Elixir Grizzly"]                 = "Élixir du grizzly",
    ["Elixir Ferocity"]                = "Élixir de férocité",
    ["Elixir Demonslaying"]            = "Élixir de tueur de démons",
    ["Elixir Arcane"]                  = "Élixir des arcanes supérieur",
    ["Elixir Fire"]                    = "Élixir de puissance de feu supérieure",
    ["Elixir Shadow"]                  = "Élixir de puissance de l'ombre",
    ["Elixir Nature"]                  = "Élixir de puissance de la nature",
    ["Elixir Owl"]                     = "Élixir de la chouette",
    ["Elixir Cleric"]                  = "Élixir des clercs supérieur",
    ["Elixir Mageblood"]               = "Élixir magesang supérieur",
    ["Elixir Whale"]                   = "Élixir de la baleine",
    ["Elixir Sages"]                   = "Élixir des sages",
    ["Elixir Defense"]                 = "Élixir de défense supérieure",
    ["Elixir TrollsBlood"]             = "Élixir de sang de troll majeur",
    ["Elixir Phalanx"]                 = "Élixir de la phalange",
    ["Elixir WickedRegen"]             = "Élixir de régénération maudite",
    ["Elixir crit taken"]              =
        "Un autre élixir à +2 % de critique est déjà suivi : un seul bonus de critique compte.",
    ["Flask taken"]                    = "Un autre flacon est déjà suivi : un seul flacon agit à la fois.",
    ["Buff tracker potions"]           = "Potions",
    ["Buff tracker potion tip"]        =
        "Le chiffre dit combien vous en avez dans vos sacs. Grisé avec le temps restant tant que son "
        .. "buff agit ou que les potions sont en recharge. Cliquez pour boire la meilleure.",
    ["Buff tracker potion option tip"] =
        "Affiche une icône avec le nombre dans vos sacs, grisée tant que son buff agit ou que les "
        .. "potions sont en recharge. Un rang inférieur compte aussi.",
    ["Potion group combat"]            = "Combat",
    ["Potion group protection"]        = "Protection",
    ["Potion group restore"]           = "Vie et mana",
    ["Potion group utility"]           = "Utilitaires",
    ["Potion Spellblasting"]           = "Potion d'explosion de sorts majeure",
    ["Potion Frenzy"]                  = "Potion de frénésie majeure",
    ["Potion Menders"]                 = "Potion de soigneur majeure",
    ["Potion MightyRage"]              = "Potion de rage puissante",
    ["Potion ElementalPurging"]        = "Potion de purge élémentaire",
    ["Potion BeastSlaying"]            = "Potion de tueur de bêtes",
    ["Potion Stoneshield"]             = "Potion de bouclier de pierre supérieure",
    ["Potion FireProt"]                = "Potion de protection contre le Feu supérieure",
    ["Potion FrostProt"]               = "Potion de protection contre le Givre supérieure",
    ["Potion NatureProt"]              = "Potion de protection contre la Nature supérieure",
    ["Potion ShadowProt"]              = "Potion de protection contre l'Ombre supérieure",
    ["Potion ArcaneProt"]              = "Potion de protection contre les Arcanes supérieure",
    ["Potion HolyProt"]                = "Potion de protection contre le Sacré supérieure",
    ["Potion Healing"]                 = "Potion de soins majeure",
    ["Potion DiscoloredHealing"]       = "Potion de soins majeure décolorée",
    ["Potion Mana"]                    = "Potion de mana majeure",
    ["Potion Rejuvenation"]            = "Potion de régénération majeure",
    ["Potion DreamlessSleep"]          = "Potion de sommeil sans rêve supérieure",
    ["Potion FreeAction"]              = "Potion d'action libre",
    ["Potion LivingAction"]            = "Potion d'action vivante",
    ["Potion Invulnerability"]         = "Potion d'invulnérabilité limitée",
    ["Potion Restorative"]             = "Potion de restauration",
    ["Potion Purification"]            = "Potion de purification",

    -- Module Sparkles (Forever)
    ["Sparkles"]                       = "Scintillements",
    ["Loot"]                           = "Butin",
    ["Quest item sparkles"]            = "Faire scintiller les objets de quête",
    ["Quest item sparkles tip"] =
        "Garde l'étincelle sur les objets de quête, même après un préréglage graphique "
        .. "qui l'éteint. Éteint les contours des objets. Décocher demande de redémarrer "
        .. "le jeu.",
    ["Nearest object icon"]            = "Icône sur l'objet le plus proche",
    ["Nearest object icon tip"] =
        "Affiche l'icône du jeu au-dessus de l'herbe, du filon, du coffre ou de l'objet "
        .. "de quête le plus proche. Le jeu s'arrête vers 15 mètres.",

    -- Module EnchantTracker (Forever)
    ["Enchant tracker"]                = "Suivi des enchantements",
    ["Enchant tracker slots"]          = "Enchantements à suivre",
    ["Enchant slot Head"]              = "Tête",
    ["Enchant slot Neck"]              = "Cou",
    ["Enchant slot Shoulder"]          = "Épaules",
    ["Enchant slot Back"]              = "Dos",
    ["Enchant slot Chest"]             = "Torse",
    ["Enchant slot Wrist"]             = "Poignets",
    ["Enchant slot Hands"]             = "Mains",
    ["Enchant slot Legs"]              = "Jambes",
    ["Enchant slot Feet"]              = "Pieds",
    ["Enchant slot MainHand"]          = "Main droite",
    ["Enchant slot OffHand"]           = "Main gauche",
    ["Enchant slot Ranged"]            = "Distance",
    ["Enchant group Armor kits"]       = "Renforts d'armure",
    ["Enchant group One-hand"]         = "Arme à une main",
    ["Enchant group Two-hand"]         = "Arme à deux mains",
    ["Enchant group Shield"]           = "Bouclier",
    ["Enchant group Held"]             = "Tenu en main gauche",
    ["Enchant needs profession 182"]   = "Demande l'herboristerie.",
    ["Enchant needs profession 186"]   = "Demande le minage.",
    ["Enchant needs profession 393"]   = "Demande le dépeçage.",
    ["Enchant needs profession 356"]   = "Demande la pêche.",
    ["Enchant profession 182"]         = "(herboriste)",
    ["Enchant profession 186"]         = "(mineur)",
    ["Enchant profession 393"]         = "(dépeceur)",
    ["Enchant profession 356"]         = "(pêcheur)",
    ["Ench Grand Crusader"]                       = "Grand croisé",
    ["Ench Grand Inquisitor"]                     = "Grand inquisiteur",
    ["Ench Grand Arcanist"]                       = "Grand arcaniste",
    ["Ench Law of Nature"]                        = "Loi de la nature",
    ["Ench Living Stats"]                         = "Caractéristiques vivantes",
    ["Ench Luminarian's Binding"]                 = "Lien du luminarien",
    ["Ench Biznicks 247x128 Accurascope"]         = "Précisoscope 247x128 de Biznicks",
    ["Ench fx Hit"]                      = "+%d %% de toucher",
    ["Enchant ranks tip"]              = "N'importe quel rang compte ; seul le dernier est vert :",
    ["Enchant expected"]               = "Manquant. Suivi : %s",
    ["Enchant sheet text"]             = "Détails des enchantements",
    ["Enchant sheet text tip"]         = "Écrit le nom et l'effet de chaque enchantement à la place des icônes.",
    ["Ench Absorption"]                           = "Absorption",
    ["Ench Accurate Scope"]                       = "Lunette précise",
    ["Ench Advanced Herbalism"]                   = "Herboristerie avancée",
    ["Ench Advanced Mining"]                      = "Minage avancé",
    ["Ench Advanced Skinning"]                    = "Dépeçage avancé",
    ["Ench Agility"]                              = "Agilité",
    ["Ench Arcane Power"]                         = "Puissance des Arcanes",
    ["Ench Arcanum of Focus"]                     = "Arcanum de focalisation",
    ["Ench Arcanum of Protection"]                = "Arcanum de protection",
    ["Ench Arcanum of Rapidity"]                  = "Arcanum de rapidité",
    ["Ench Critical Strike"]                      = "Coup critique",
    ["Ench Crude Scope"]                          = "Lunette grossière",
    ["Ench Crusader"]                             = "Croisé",
    ["Ench Deadly Scope"]                         = "Lunette mortelle",
    ["Ench Defense"]                              = "Défense",
    ["Ench Deflection"]                           = "Déviation",
    ["Ench Demonslaying"]                         = "Tueur de démons",
    ["Ench Dodge"]                                = "Esquive",
    ["Ench Excellent Spirit"]                     = "Esprit remarquable",
    ["Ench Excellent Stamina"]                    = "Endurance remarquable",
    ["Ench Fiery Weapon"]                         = "Arme flamboyante",
    ["Ench Fire Power"]                           = "Puissance du feu",
    ["Ench Fire Resistance"]                      = "Résistance au feu",
    ["Ench Fishing"]                              = "Pêche",
    ["Ench Frost Power"]                          = "Puissance du givre",
    ["Ench Frost Resistance"]                     = "Résistance au givre",
    ["Ench Grand Sorcerer"]                       = "Grand sorcier",
    ["Ench Greater Agility"]                      = "Agilité supérieure",
    ["Ench Greater Defense"]                      = "Défense supérieure",
    ["Ench Greater Fire Resistance"]              = "Résistance au feu supérieure",
    ["Ench Greater Impact"]                       = "Impact supérieur",
    ["Ench Greater Intellect"]                    = "Intelligence supérieure",
    ["Ench Greater Nature Resistance"]            = "Résistance à la nature supérieure",
    ["Ench Greater Resistance"]                   = "Résistance supérieure",
    ["Ench Greater Spellpower"]                   = "Puissance des sorts supérieure",
    ["Ench Greater Spirit"]                       = "Esprit supérieur",
    ["Ench Greater Stamina"]                      = "Endurance supérieure",
    ["Ench Greater Stats"]                        = "Caractéristiques supérieures",
    ["Ench Greater Strength"]                     = "Force supérieure",
    ["Ench Greater Striking"]                     = "Frappe supérieure",
    ["Ench Healing Power"]                        = "Puissance de soin",
    ["Ench Heavy Armor Kit"]                      = "Renfort d'armure lourd",
    ["Ench Herbalism"]                            = "Herboristerie",
    ["Ench Holy Power"]                           = "Puissance du Sacré",
    ["Ench Icy Chill"]                            = "Frisson glacial",
    ["Ench Impact"]                               = "Impact",
    ["Ench Inferior Stamina"]                     = "Endurance infime",
    ["Ench Insight"]                              = "Perspicacité",
    ["Ench Intellect"]                            = "Intelligence",
    ["Ench Iron Counterweight"]                   = "Contrepoids en fer",
    ["Ench Iron Shield Spike"]                    = "Pointe de bouclier en fer",
    ["Ench Lesser Absorption"]                    = "Absorption mineure",
    ["Ench Lesser Agility"]                       = "Agilité mineure",
    ["Ench Lesser Arcanum of Constitution"]       = "Arcanum de constitution inférieur",
    ["Ench Lesser Arcanum of Resilience"]         = "Arcanum de résilience inférieur",
    ["Ench Lesser Arcanum of Rumination"]         = "Arcanum de rumination inférieur",
    ["Ench Lesser Arcanum of Tenacity"]           = "Arcanum de ténacité inférieur",
    ["Ench Lesser Arcanum of Voracity (Agility)"] = "Arcanum de voracité inférieur (Agilité)",
    ["Ench Lesser Arcanum of Voracity (Intellect)"] = "Arcanum de voracité inférieur (Intelligence)",
    ["Ench Lesser Arcanum of Voracity (Spirit)"]  = "Arcanum de voracité inférieur (Esprit)",
    ["Ench Lesser Arcanum of Voracity (Stamina)"] = "Arcanum de voracité inférieur (Endurance)",
    ["Ench Lesser Arcanum of Voracity (Strength)"] = "Arcanum de voracité inférieur (Force)",
    ["Ench Lesser Beastslayer"]                   = "Tueur de bêtes mineur",
    ["Ench Lesser Block"]                         = "Blocage mineur",
    ["Ench Lesser Deflection"]                    = "Déviation mineure",
    ["Ench Lesser Elemental Slayer"]              = "Tueur d'élémentaires mineur",
    ["Ench Lesser Fire Resistance"]               = "Résistance au feu mineure",
    ["Ench Lesser Healing Power"]                 = "Puissance de soin mineure",
    ["Ench Lesser Impact"]                        = "Impact mineur",
    ["Ench Lesser Intellect"]                     = "Intelligence mineure",
    ["Ench Lesser Protection"]                    = "Protection mineure",
    ["Ench Lesser Shadow Resistance"]             = "Résistance à l'ombre mineure",
    ["Ench Lesser Spirit"]                        = "Esprit mineur",
    ["Ench Lesser Stamina"]                       = "Endurance mineure",
    ["Ench Lesser Stats"]                         = "Caractéristiques mineures",
    ["Ench Lesser Strength"]                      = "Force mineure",
    ["Ench Lesser Striking"]                      = "Frappe mineure",
    ["Ench Lifestealing"]                         = "Vol de vie",
    ["Ench Light Armor Kit"]                      = "Renfort d'armure léger",
    ["Ench Lotus Claw"]                           = "Griffe de lotus",
    ["Ench Major Intellect"]                      = "Intelligence majeure",
    ["Ench Major Spirit"]                         = "Esprit majeur",
    ["Ench Major Stamina"]                        = "Endurance majeure",
    ["Ench Mana Regeneration"]                    = "Régénération de mana",
    ["Ench Medium Armor Kit"]                     = "Renfort d'armure moyen",
    ["Ench Mighty Healing Power"]                 = "Puissance de soin formidable",
    ["Ench Mighty Intellect"]                     = "Intelligence formidable",
    ["Ench Mighty Spell Power"]                   = "Puissance des sorts formidable",
    ["Ench Mighty Spirit"]                        = "Esprit formidable",
    ["Ench Mining"]                               = "Minage",
    ["Ench Minor Absorption"]                     = "Absorption inférieure",
    ["Ench Minor Agility"]                        = "Agilité inférieure",
    ["Ench Minor Beastslayer"]                    = "Tueur de bêtes inférieur",
    ["Ench Minor Deflection"]                     = "Déviation inférieure",
    ["Ench Minor Haste"]                          = "Hâte inférieure",
    ["Ench Minor Healing Power"]                  = "Puissance de soin inférieure",
    ["Ench Minor Impact"]                         = "Impact inférieur",
    ["Ench Minor Intellect"]                      = "Intelligence inférieure",
    ["Ench Minor Protection"]                     = "Protection inférieure",
    ["Ench Minor Resistance"]                     = "Résistance inférieure",
    ["Ench Minor Speed"]                          = "Vitesse inférieure",
    ["Ench Minor Spirit"]                         = "Esprit inférieur",
    ["Ench Minor Stamina"]                        = "Endurance inférieure",
    ["Ench Minor Stats"]                          = "Caractéristiques inférieures",
    ["Ench Minor Strength"]                       = "Force inférieure",
    ["Ench Minor Striking"]                       = "Frappe inférieure",
    ["Ench Mithril Shield Spike"]                 = "Pointe de bouclier en mithril",
    ["Ench Mithril Spurs"]                        = "Éperons en mithril",
    ["Ench Natural Power"]                        = "Puissance de la nature",
    ["Ench Recovery"]                             = "Récupération",
    ["Ench Resistance"]                           = "Résistance",
    ["Ench Revelation"]                           = "Révélation",
    ["Ench Riding Skill"]                         = "Monte",
    ["Ench Rugged Armor Kit"]                     = "Renfort d'armure robuste",
    ["Ench Shadow Power"]                         = "Puissance de l'ombre",
    ["Ench Skinning"]                             = "Dépeçage",
    ["Ench Sniper Scope"]                         = "Lunette de tireur d'élite",
    ["Ench Speed"]                                = "Vitesse",
    ["Ench Spell Power"]                          = "Puissance des sorts",
    ["Ench Spellblasting"]                        = "Explosion de sorts",
    ["Ench Spirit"]                               = "Esprit",
    ["Ench Stamina"]                              = "Endurance",
    ["Ench Standard Scope"]                       = "Lunette standard",
    ["Ench Stats"]                                = "Caractéristiques",
    ["Ench Stealth"]                              = "Camouflage",
    ["Ench Strength"]                             = "Force",
    ["Ench Striking"]                             = "Frappe",
    ["Ench Subtlety"]                             = "Subtilité",
    ["Ench Superior Agility"]                     = "Agilité excellente",
    ["Ench Superior Defense"]                     = "Défense excellente",
    ["Ench Superior Deflection"]                  = "Déviation excellente",
    ["Ench Superior Impact"]                      = "Impact excellent",
    ["Ench Superior Intellect"]                   = "Intelligence excellente",
    ["Ench Superior Spirit"]                      = "Esprit excellent",
    ["Ench Superior Stamina"]                     = "Endurance excellente",
    ["Ench Superior Strength"]                    = "Force excellente",
    ["Ench Superior Striking"]                    = "Frappe excellente",
    ["Ench Thick Armor Kit"]                      = "Renfort d'armure épais",
    ["Ench Thorium Shield Spike"]                 = "Pointe de bouclier en thorium",
    ["Ench Threat"]                               = "Menace",
    ["Ench Unholy Weapon"]                        = "Arme impie",
    ["Ench Winter's Might"]                       = "Puissance de l'hiver",
    ["Ench Wisdom"]                               = "Sagesse",

    ["Enchant rank line"]                = "%s : %s",
    ["Ench fx Str"]                      = "+%d Force",
    ["Ench fx Agi"]                      = "+%d Agilité",
    ["Ench fx Sta"]                      = "+%d Endurance",
    ["Ench fx Int"]                      = "+%d Intelligence",
    ["Ench fx Spi"]                      = "+%d Esprit",
    ["Ench fx Stats"]                    = "+%d à toutes les caractéristiques",
    ["Ench fx Def"]                      = "+%d Défense",
    ["Ench fx SP"]                       = "+%d puissance des sorts",
    ["Ench fx Heal"]                     = "+%d aux soins",
    ["Ench fx SDmg"]                     = "+%d aux dégâts des sorts",
    ["Ench fx Wpn"]                      = "+%d aux dégâts de l'arme",
    ["Ench fx Armor"]                    = "+%d armure",
    ["Ench fx Regen"]                    = "+%d mana toutes les 5 s",
    ["Ench fx HP"]                       = "+%d points de vie",
    ["Ench fx Mana"]                     = "+%d mana",
    ["Ench fx AP"]                       = "+%d puissance d'attaque",
    ["Ench fx BlockPct"]                 = "+%d %% de chances de bloquer",
    ["Ench fx Crit"]                     = "+%d %% de coups critiques",
    ["Ench fx Dodge"]                    = "+%d %% d'esquive",
    ["Ench fx Haste"]                    = "+%d %% de vitesse d'attaque et d'incantation",
    ["Ench fx AtkSpeed"]                 = "+%d %% de vitesse d'attaque",
    ["Ench fx Speed"]                    = "+%d %% de vitesse de déplacement",
    ["Ench fx MountSpeed"]               = "+%d %% de vitesse en monture",
    ["Ench fx Threat"]                   = "+%d %% de menace",
    ["Ench fx LessThreat"]               = "-%d %% de menace",
    ["Ench fx FireRes"]                  = "+%d résistance au feu",
    ["Ench fx FrostRes"]                 = "+%d résistance au givre",
    ["Ench fx ShadowRes"]                = "+%d résistance à l'ombre",
    ["Ench fx NatureRes"]                = "+%d résistance à la nature",
    ["Ench fx AllRes"]                   = "+%d à toutes les résistances",
    ["Ench fx FireDmg"]                  = "+%d aux dégâts de feu",
    ["Ench fx FrostDmg"]                 = "+%d aux dégâts de givre",
    ["Ench fx ShadowDmg"]                = "+%d aux dégâts d'ombre",
    ["Ench fx NatureDmg"]                = "+%d aux dégâts de nature",
    ["Ench fx ArcaneDmg"]                = "+%d aux dégâts des arcanes",
    ["Ench fx HolyDmg"]                  = "+%d aux dégâts du Sacré",
    ["Ench fx Herb"]                     = "+%d en herboristerie",
    ["Ench fx Mining"]                   = "+%d en minage",
    ["Ench fx Skinning"]                 = "+%d en dépeçage",
    ["Ench fx Fishing"]                  = "+%d en pêche",
    ["Ench fx Beast"]                    = "+%d dégâts contre les bêtes",
    ["Ench fx Elemental"]                = "+%d dégâts contre les élémentaires",
    ["Ench fx ScopeDmg"]                 = "+%d aux dégâts à distance",
    ["Ench fx Spike"]                    = "%d-%d dégâts à l'attaquant sur un blocage",
    ["Ench fx Absorb"]                   = "%d %% de chances sur coup reçu d'absorber %d dégâts",
    ["Ench fx Fiery"]                    = "Chance au toucher : %d dégâts de feu",
    ["Ench fx Crusader"]                 = "Chance au toucher : soin et +100 Force pendant 15 s",
    ["Ench fx Lifestealing"]             = "Chance au toucher : draine la vie de la cible",
    ["Ench fx Unholy"]                   = "Chance au toucher : malédiction réduisant ses dégâts de mêlée",
    ["Ench fx IcyChill"]                 = "Chance au toucher : ralentit les déplacements et attaques de la cible",
    ["Ench fx Demonslaying"]             = "Chance au toucher : étourdit et blesse les démons",
    ["Ench fx Insight"]                  = "Chance à l'incantation : +100 % d'Esprit pendant 10 s",
    ["Ench fx Recovery"]                 = "Parade ou esquive subie : soigne 5 % de la vie max (10 s de recharge)",
    ["Ench fx Revelation"]               = "Après un sort sans critique : +100 % de critique au sort suivant",
    ["Ench fx Stealth"]                  = "Camouflage comme un niveau de plus",
    ["Ench fx LotusClaw"]                = "Petite chance de Lotus de mort sur les herbes d'Hyjal",
    ["Ench fx Riding"]                   = "Léger bonus de vitesse en monture",
    ["Ench Mystic Medium Armor Kit"]              = "Renfort d'armure moyen mystique",
    ["Ench Mystic Heavy Armor Kit"]               = "Renfort d'armure lourd mystique",
    ["Ench Mystic Thick Armor Kit"]               = "Renfort d'armure épais mystique",
    ["Ench Mystic Rugged Armor Kit"]              = "Renfort d'armure robuste mystique",
    ["Ench Forceful Medium Armor Kit"]            = "Renfort d'armure moyen puissant",
    ["Ench Forceful Heavy Armor Kit"]             = "Renfort d'armure lourd puissant",
    ["Ench Forceful Thick Armor Kit"]             = "Renfort d'armure épais puissant",
    ["Ench Forceful Rugged Armor Kit"]            = "Renfort d'armure robuste puissant",
    ["Ench Core Armor Kit"]                       = "Renfort d'armure du Magma",
    ["Enchant shoulder none"]                     = "Aucun enchantement d'épaules n'existe encore sur Forever.",
})
