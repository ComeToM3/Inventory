#!/usr/bin/env python3
"""V4-09-c8 — enrichissement lexical FR des concepts déjà représentés (sans expansion graphique).

Sources de conception (hors redistribution de corpus tiers) :
- inventaire des clés catalogue et lacunes du dictionnaire Inventory ;
- connaissances terminologiques courantes FR / FR-QC (usage domestique, bricolage,
  électro, bureau, outdoor) ;
- appellations commerciales génériques d’usage courant (ex. Nespresso, iPhone)
  uniquement lorsqu’elles désignent clairement l’objet.

N’introduit pas de nouvelle langue. N’ajoute pas de simples pluriels ni de variantes
déjà couvertes si le terme normalisé existe déjà pour la même clé.
"""

from __future__ import annotations

import json
import re
import subprocess
from collections import Counter, defaultdict
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "tool" / "gen_icon_dictionary.py"
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
DICT = ROOT / "lib" / "core" / "icons" / "inventory_icon_dictionary.dart"
OUT = qualification_path(ROOT / "docs" / "rapport-v4" / "_v4-09-c8")

# (key, type, boost, *terms) — type I/C/L/None
# Nature: synonym | regional_qc | familiar | technical | compound | commercial | specific
ENRICH: list[tuple] = [
    # ——— Zéro couverture ———
    ("attic_space", "L", 1, "espace sous combles", "piece sous toit", "pièce sous toit"),
    ("crib_bed", "I", 1, "lit bebe combine", "lit bébé combiné", "lit a barreaux", "lit à barreaux"),
    ("ketchup", "I", 2, "ketchup", "catsup", "sauce tomate ketchup"),
    ("nail_clipper", "I", 2, "coupe ongles", "coupe-ongles", "ciseaux a ongles", "ciseaux à ongles"),
    ("hearing_aid", "I", 2, "prothese auditive", "prothèse auditive", "appareil auditif", "aide auditive", "hearing aid"),
    ("thermometer_oral", "I", 2, "thermometre buccal", "thermomètre buccal", "thermometre oral", "thermomètre oral"),
    ("dustpan", "I", 2, "pelle a poussiere", "pelle à poussière", "ramasse poussiere", "ramasse-poussière", "dustpan"),
    ("disinfectant", "I", 2, "desinfectant", "désinfectant", "desinfectant surfaces", "désinfectant surfaces", "lysol"),
    ("hamper", "C", 2, "panier a linge", "panier à linge", "bac a linge", "bac à linge", "hamper", "corbeille a linge"),
    ("hdmi_cable", "I", 2, "cable hdmi", "câble hdmi", "fil hdmi", "cordon hdmi"),
    ("radio_clock", "I", 2, "radio reveil", "radio-réveil", "radio réveil", "reveil radio", "réveil radio"),
    ("scooter", "I", 2, "trottinette", "scooter", "patinette", "trottinette electrique", "trottinette électrique"),
    ("swim_goggles", "I", 2, "lunettes de natation", "lunettes de piscine", "masque de natation", "swim goggles"),
    ("surfboard", "I", 2, "planche de surf", "surf", "surfboard", "planche surf"),
    ("tote_bag", "C", 2, "cabas", "sac cabas", "tote bag", "sac fourre tout", "sac fourre-tout"),
    ("jewelry_bracelet", "I", 2, "bracelet", "bracelet bijou", "gourmette", "bracelet jonc"),
    ("instrument_ukulele", "I", 2, "ukulele", "ukulélé", "ukulelé"),
    ("instrument_violin", "I", 2, "violon", "violin", "alto"),
    ("instrument_drums", "I", 2, "batterie instrument", "batterie musique", "drums", "caisse claire", "tom drum"),
    ("lu_pencil", "I", 1, "crayon a papier", "crayon à papier", "crayon mine", "portemine"),
    ("lu_blinds", "I", 1, "store venitien", "store vénitien", " Persienne lucide"),  # fix typo below
    ("lu_bus", "I", 1, "autobus", "autobus scolaire", "minibus"),
    ("lu_calculator", "I", 1, "calculette", "machine a calculer", "machine à calculer"),
    ("lu_construction", "I", 1, "chantier", "travaux construction", "zone de travaux"),
    ("lu_croissant", "I", 2, "croissant", "croissant au beurre", "viennoiserie croissant"),
    ("lu_fire_extinguisher", "I", 1, "extincteur incendie", "extincteur portatif"),
    ("lu_gamepad", "I", 1, "manette de jeu", "pad de jeu", "controleur jeu", "contrôleur jeu"),
    ("lu_heater", "I", 2, "radiateur electrique", "radiateur électrique", "chaufferette", "convecteur", "plinthe chauffante"),
    ("lu_factory", "L", 1, "usine", "manufacture", "fabrique", "atelier industriel"),
    ("lu_headset", "I", 1, "casque avec micro", "micro-casque", "oreillettes micro"),
    ("lu_volleyball", "I", 1, "ballon de volley", "volley-ball", "volleyball"),
    ("lu_luggage", "C", 1, "bagages", "valise voyage", "sac de voyage"),
    # ——— Cuisine / électroménager ———
    ("fridge", "I", 2, "frigidaire", "refrigerateur americain", "réfrigérateur américain", "congelo combine", "congèle combiné", "frigo americain"),
    ("microwave", "I", 2, "four a micro ondes", "four à micro-ondes", "mini four micro ondes"),
    ("oven", "I", 2, "four encastrable", "four pyrolyse", "four chaleur tournante", "cuisiniere electrique", "cuisinière électrique"),
    ("dishwasher", "I", 2, "lave vaisselle encastrable", "lave-vaisselle pose libre"),
    ("wash", "I", 2, "laveuse", "secheuse", "sécheuse", "laveuse secheuse", "laveuse-sécheuse", "combiné laveuse"),
    ("kettle", "I", 2, "bouilloire electrique", "bouilloire électrique", "bouilloire sans fil"),
    ("toaster", "I", 2, "grille-pain 2 tranches", "grille pain 4 tranches", "toaster oven"),
    ("coffee_maker", "I", 2, "machine a espresso", "machine à espresso", "cafetiere filtre", "cafetière filtre", "cafetiere italienne", "cafetière italienne", "moka", "french press", "presse francaise", "presse française"),
    ("blender", "I", 2, "melangeur", "mélangeur", "blender smoothie", "mixeur plongeant", "pied mixeur", "mixer plongeur"),
    ("vacuum", "I", 2, "aspirateur balai", "aspirateur traineau", "aspirateur traîneau", "aspirateur robot", "roomba", "dyson", "hoover"),
    ("iron", "I", 2, "fer a vapeur", "fer à vapeur", "centrale vapeur"),
    ("ceiling_fan", "I", 2, "ventilateur de plafond", "ventilateur sur pied", "ventilateur de table"),
    ("air", "I", 1, "climatiseur", "air climatise", "air climatisé", "thermo pompe", "thermopompe", "climatisation"),
    ("local_cafe", "I", 1, "cafe moulu", "café moulu", "cafe en grains", "café en grains", "cafe soluble", "café soluble", "cafe instantane", "café instantané"),
    ("oil", "I", 1, "huile vegetale", "huile végétale", "huile de tournesol", "huile de canola", "huile d olive extra vierge"),
    ("spice", "I", 1, "epices", "épices", "melange d epices", "mélange d'épices", "herbes de provence"),
    ("pasta", "I", 1, "pates alimentaires", "pâtes alimentaires", "spaghetti", "penne", "macaroni", "nouilles"),
    ("meat", "I", 0, "viande hachee", "viande hachée"),
    ("beef_meat", "I", 1, "steak", "entrecote", "entrecôte", "rosbif", "boeuf hache", "bœuf haché"),
    ("seafood", "I", 1, "filet de poisson", "saumon", "morue", "tilapia", "fruits de mer"),
    ("wine", "I", 1, "bouteille de vin", "vin rouge", "vin blanc", "vin rose", "vin rosé"),
    ("local_drink", "I", 1, "biere en canette", "bière en canette", "biere pression", "bière pression", "microbrasserie"),
    ("water", "I", 0, "eau embouteillee", "eau embouteillée", "eau de source"),
    ("sparkling_water", "I", 1, "eau gazeuse", "eau petillante", "eau pétillante", "perrier"),
    ("soda_can", "I", 1, "liqueur douce", "boisson gazeuse canette", "cola", "soft drink"),
    ("chocolate", "I", 1, "chocolat noir", "chocolat au lait", "tablette de chocolat", "cacao"),
    ("honey", "I", 1, "miel liquide", "miel cremeux", "miel crémeux", "rayon de miel"),
    ("jam", "I", 1, "confiture de fraises", "marmelade", "gelee", "gelée"),
    ("sauce", "I", 1, "sauce tomate", "sauce BBQ", "sauce soya", "sauce soja"),
    ("soup", "I", 1, "soupe en conserve", "potage", "bouillon", "soupe minute"),
    ("bread_loaf", "I", 1, "baguette", "pain tranche", "pain tranché", "pain de mie", "ciabatta", "miche"),
    ("cheese_block", "I", 1, "fromage râpé", "fromage rape", "cheddar", "mozzarella", "brie"),
    ("chicken_meat", "I", 1, "poulet entier", "hauts de cuisse", "blanc de poulet", "pilons"),
    ("rice_bowl", "I", 1, "riz basmati", "riz jasmin", "riz complet", "riz arborio"),
    ("cutting_board", "I", 1, "planche a decouper bois", "planche à découper bois", "planche plastique"),
    ("pantry", "L", 1, "garde manger", "garde-manger", "cellier", "reserre", "réserve alimentaire"),
    ("freezer", "I", 1, "congelateur coffre", "congélateur coffre", "congelateur armoire", "congélateur armoire", "freezer"),
    # ——— Outillage / bricolage ———
    ("drill", "I", 2, "perceuse a percussion", "perceuse à percussion", "visseuse a choc", "visseuse à choc", "drill driver", "makita", "dewalt", "milwaukee"),
    ("build", "I", 1, "boite a outils", "boîte à outils", "outillage", "outils", "tournevis cruciforme", "tournevis plat", "tournevis phillips", "escabeau", "echelle pliante", "échelle pliante", "marteau de charpentier", "marteau arrache-clou", "masse", "maillet"),
    ("handyman", "I", 1, "cles mixtes", "clés mixtes", "jeu de cles", "jeu de clés", "echelle telescopique", "échelle télescopique"),
    ("pliers", "I", 2, "pince multiprise", "pince universelle", "pince coupante", "pince a bec", "pince à bec"),
    ("circular_saw", "I", 1, "scie circulaire", "scie egohine", "scie égoïne", "scie a metaux", "scie à métaux", "scie sauteuse", "scie à onglet"),
    ("shovel", "I", 1, "pelle a neige", "pelle à neige", "pelle carree", "pelle carrée", "beche", "bêche"),
    ("lu_pickaxe", "I", 1, "hachette", "hache a bois", "hache à bois", "pioche", "cognée", "cognee"),
    ("tape_measure", "I", 1, "ruban a mesurer", "ruban à mesurer", "metre ruban", "mètre ruban", "tape measure"),
    ("level_tool", "I", 1, "niveau a bulle", "niveau à bulle", "niveau laser"),
    ("flashlight", "I", 1, "lampe de poche", "lampe frontale", "lanterne", "maglite"),
    ("extension_cord", "I", 1, "rallonge electrique", "rallonge électrique", "corde d extension", "corde d'extension", "rallonge exterieure", "rallonge extérieure"),
    ("power_strip", "I", 1, "barre d alimentation parafoudre", "parabarde", "power bar"),
    ("charger", "I", 2, "bloc chargeur", "chargeur mural usb", "chargeur induction", "chargeur sans fil", "chargeur magsafe"),
    ("paint_roller", "I", 1, "rouleau a peinture", "rouleau à peinture", "manchon a peinture", "manchon à peinture"),
    ("paint_bucket", "I", 1, "pot de peinture", "seau a peinture", "seau à peinture", "peinture latex"),
    # ——— Électronique / multimédia ———
    ("laptop", "I", 2, "portable windows", "ordi portable", "ultrabook", "surface pro"),
    ("desktop", "I", 1, "tour informatique", "pc gamer", "ordinateur fixe"),
    ("computer", "I", 1, "ordi", "micro ordinateur", "micro-ordinateur"),
    ("smartphone", "I", 2, "cell", "telephone intelligent", "téléphone intelligent", "galaxy", "pixel"),
    ("tablet", "I", 1, "tablette tactile", "tablette graphique android"),
    ("headphones", "I", 2, "ecouteurs supra auriculaires", "écouteurs supra-auriculaires", "casque bluetooth", "airpods max"),
    ("headset", "I", 1, "casque gamer", "casque teletravail", "casque télétravail"),
    ("speaker", "I", 1, "enceinte bluetooth", "enceinte portable", "enceinte intelligente", "homepod", "echo dot"),
    ("bluetooth_speaker", "I", 2, "haut parleur bluetooth", "haut-parleur bluetooth", "enceinte sans fil"),
    ("tv", "I", 2, "tele intelligente", "télé intelligente", "ecran plat", "écran plat", "oled", "qled"),
    ("monitor", "I", 1, "ecran d ordinateur", "écran d'ordinateur", "moniteur 27 pouces", "ecran 4k", "écran 4k"),
    ("print", "I", 1, "imprimante laser", "imprimante jet d encre", "imprimante jet d'encre", "multifonction", "photocopieuse"),
    ("router", "I", 2, "modem routeur", "modem-routeur", "borne wifi", "borne wi-fi", "routeur mesh"),
    ("camera", "I", 1, "appareil photo numerique", "appareil photo numérique", "bridge", "compact"),
    ("videocam", "I", 1, "camera d action", "caméra d'action", "gopro", "camera de surveillance", "caméra de surveillance"),
    ("keyboard", "I", 1, "clavier mecanique", "clavier mécanique", "clavier sans fil", "clavier ergonomique"),
    ("mouse", "I", 1, "souris sans fil", "souris optique", "souris ergonomique", "trackball"),
    ("hard_drive", "I", 1, "disque externe", "disque dur externe", "ssd externe", "cle ssd", "clé ssd"),
    ("usb", "I", 1, "memoire usb", "mémoire usb", "stick usb", "cle usb 64 go", "clé usb 64 go"),
    ("sd_card", "I", 1, "carte micro sd", "carte microSD", "carte memoire photo", "carte mémoire photo"),
    ("battery", "I", 1, "piles AA", "piles AAA", "batterie rechargeable", "accu"),
    ("gamepad", "I", 2, "manette xbox", "manette playstation", "manette switch", "controleur", "contrôleur"),
    ("tv", "I", 1, "telecommande tv", "télécommande tv", "telecommande universelle", "télécommande universelle"),
    # ——— Mobilier / maison ———
    ("chair", "I", 1, "chaise pliante", "chaise de cuisine", "chaise empilable"),
    ("chair_alt", "I", 1, "fauteuil de bureau", "chaise ergonomique", "siege gaming", "siège gaming"),
    ("weekend", "I", 1, "sofa sectionnel", "sofa-lit", "sofa lit", "futon", "causeuse 2 places"),
    ("bed", "I", 1, "lit queen", "lit king", "cadre de lit", "lit plateforme"),
    ("desk", "I", 1, "bureau d ordinateur", "bureau d'ordinateur", "table de travail", "bureau assis debout", "bureau assis-debout"),
    ("table_restaurant", "I", 1, "table de cuisine", "table basse", "table a cafe", "table à café"),
    ("lamp", "I", 1, "lampe de chevet", "lampe sur pied", "lampadaire", "lampe de bureau"),
    ("blinds", "I", 1, "store a enroulement", "store à enroulement", "store bandelettes", "store cellulaire"),
    ("curtain", "I", 1, "rideaux occultants", "rideau doublure", "tringle a rideau", "tringle à rideau"),
    ("inventory_2", "C", 1, "armoire de chambre", "commode 6 tiroirs", "buffet de cuisine", "vaisselier"),
    ("shelves", "C", 1, "etagere murale", "étagère murale", "bibliotheque ouverte", "bibliothèque ouverte", "etagere industrielle", "étagère industrielle"),
    ("drawer", "C", 1, "commode a tiroirs", "commode à tiroirs", "chiffonnier"),
    ("safe", "C", 1, "coffre-fort numerique", "coffre-fort numérique", "coffre a combinaisons", "coffre à combinaison"),
    ("laundry_basket", "C", 1, "panier a linge sale", "panier à linge sale", "bac a linge sale"),
    ("mirror", "I", 1, "miroir mural", "miroir de salle de bain", "psyché", "psyche"),
    ("bathtub", "I", 1, "bain tourbillon", "bain a remous", "bain à remous", "baignoire ilot", "baignoire îlot"),
    ("bathroom", "L", 1, "toilettes", "cabinet d aisance", "cabinet d'aisance", "salle d eau"),
    ("toilet_brush", "I", 1, "brosse a toilette", "brosse à toilette", "balayette WC"),
    ("shower", "I", 1, "cabine de douche", "pomme de douche", "douche a l italienne", "douche à l'italienne"),
    # ——— Vêtements / accessoires ———
    ("apparel", "I", 1, "vetements", "vêtements", "habits", "fringues", "hardes"),
    ("shirt", "I", 1, "chemisier", "chemise habillée", "polo", "chemisette"),
    ("checkroom", "I", 1, "portemanteau mural", "patère murale", "accroche manteau"),
    ("shoes", "I", 1, "soulier", "souliers", "chaussures de ville", "espadrilles"),
    ("boots_winter", "I", 1, "bottes d hiver", "bottes d'hiver", "botte fourree", "botte fourrée", "sorel"),
    ("hiking_boots", "I", 1, "chaussures de marche", "bottes de trek", "souliers de randonnee", "souliers de randonnée"),
    ("running_shoes", "I", 1, "espadrilles de course", "souliers de course", "running", "sneakers"),
    ("winter_coat", "I", 1, "manteau d hiver", "manteau d'hiver", "pardessus", "anorak", "parka"),
    ("beanie", "I", 2, "tuque", "bonnet", "bonnet d hiver", "bonnet d'hiver"),
    ("cap_hat", "I", 1, "casquette", "fedora", "casquette de baseball"),
    ("sun_hat", "I", 1, "chapeau de soleil", "chapeau de paille", "capeline"),
    ("gloves_winter", "I", 1, "mitaines", "gants d hiver", "gants d'hiver"),
    ("work_gloves", "I", 1, "gants de travail", "gants de jardinage", "gants de manutention"),
    ("scarf", "I", 1, "foulard", "cache cou", "cache-cou", "echarpe", "écharpe"),
    ("belt", "I", 1, "ceinture", "ceinturon", "sangle"),
    ("watch", "I", 1, "montre bracelet", "montre-bracelet", "montre connectee", "montre connectée", "fitbit"),
    ("wallet", "I", 1, "portefeuille", "porte monnaie", "porte-monnaie", "porte cartes", "porte-cartes"),
    ("jewelry_ring", "I", 1, "alliance", "bague de fiancailles", "bague de fiançailles", "chevaliere", "chevalière"),
    ("jewelry_necklace", "I", 1, "collier", "chaine", "chaîne", "sautoir", "pendentif"),
    ("jewelry_earrings", "I", 1, "boucles d oreilles", "boucles d'oreilles", "pendants d oreilles", "créoles", "creoles"),
    # ——— Outdoor / sport ———
    ("hiking_pack", "C", 2, "sac a dos technique", "sac à dos technique", "sac Osprey", "sac Deuter", "daypack"),
    ("sleeping_bag", "I", 2, "duvet synthetique", "duvet synthétique", "duvet duvet", "sac de couchage 3 saisons"),
    ("camping", "I", 1, "materiel de camping", "matériel de camping", "equipement camping", "équipement camping"),
    ("tent", "I", 1, "tente 2 personnes", "tente 4 personnes", "tente tunnel", "abri de camping"),
    ("bicycle", "I", 1, "velo de route", "vélo de route", "velo de montagne", "vélo de montagne", "VTT", "velo electrique", "vélo électrique", "BIXI"),
    ("pedal_bike", "I", 1, "bicyclette", "velo hybride", "vélo hybride"),
    ("binoculars", "I", 1, "jumelles d observation", "jumelles d'observation", "longue vue", "longue-vue"),
    ("compass_tool", "I", 1, "boussole", "compas de navigation"),
    ("yoga_mat", "I", 2, "tapis de sol", "tapis fitness", "tapis de pilates", "matelas de yoga"),
    ("dumbbells", "I", 1, "halteres", "haltères", "poids libres", "kettlebell"),
    ("sports_basketball", "I", 1, "ballon de basketball", "ballon de basket", "basket-ball"),
    ("sports_volleyball", "I", 1, "ballon de volleyball", "ballon de volley"),
    ("soccer_ball", "I", 1, "ballon de soccer", "ballon de foot", "ballon de football"),
    ("tennis_racket", "I", 1, "raquette de tennis", "raquette tennis"),
    ("badminton_racket", "I", 1, "raquette de badminton", "raquette badminton"),
    ("skateboard", "I", 1, "planche a roulettes", "planche à roulettes", "skate"),
    ("ski_poles", "I", 1, "batons de ski", "bâtons de ski", "batons de marche nordique"),
    ("helmet", "I", 1, "casque de velo", "casque de vélo", "casque de ski", "casque de chantier"),
    # ——— Transport ———
    ("directions_car", "I", 1, "automobile", "auto", "vehicule", "véhicule", "berline", "VUS", "SUV"),
    ("directions_bus", "I", 1, "autobus urbain", "bus scolaire", "autocar"),
    ("local_shipping", "I", 1, "camionnette", "fourgonnette", "van", "pickup", "camion plateau"),
    ("flight", "I", 1, "avion", "aeronef", "aéronef"),
    ("directions_boat", "I", 1, "bateau", "embarcation", "chaloupe", "ponton"),
    ("stroller", "I", 1, "poussette", "landau", "poussette canne"),
    ("two_wheeler", "I", 1, "moto", "motocyclette", "scooter motorise", "scooter motorisé"),
    # ——— Santé / bébé / soin ———
    ("medical", "I", 1, "trousse medicale", "trousse médicale", "materiel medical", "matériel médical"),
    ("first_aid", "I", 1, "trousse de premiers soins", "kit de premiers soins", "pansements"),
    ("medication", "I", 1, "medicament", "médicament", "comprimes", "comprimés", "gelules", "gélules", "vitamines", "pilule", "pilules"),
    ("lu_bandage", "I", 1, "pansement adhesif", "pansement adhésif", "band aid", "bandaid", "sparadrap"),
    ("baby_bottle", "I", 1, "biberon anticolique", "biberon en verre", "biberon plastique"),
    ("child_care", "I", 1, "articles pour bebe", "articles pour bébé", "puericulture", "puériculture"),
    ("crib", "I", 1, "berceau", "lit de bebe", "lit de bébé", "couchette bebe"),
    ("wheelchair", "I", 2, "fauteuil roulant manuel", "fauteuil roulant electrique", "fauteuil roulant électrique", "chaise roulante"),
    ("lu_stethoscope", "I", 1, "stethoscope medical", "stéthoscope médical", "stethoscope", "stéthoscope"),
    ("thermometer_oral", "I", 1, "thermometre frontal", "thermomètre frontal", "thermometre auriculaire", "thermomètre auriculaire"),
    # ——— Bureau / école ———
    ("menu_book", "I", 1, "manuel scolaire", "livre de recettes", "roman", "essai"),
    ("book", "I", 1, "ouvrage", "tome", "volume"),
    ("notebook_paper", "I", 1, "cahier ligné", "cahier ligne", "cahier quadrille", "cahier quadrillé", "carnet de notes"),
    ("pen", "I", 1, "stylo bille", "stylo-bille", "stylo plume", "stylo gel", "bic"),
    ("lu_pencil", "I", 1, "crayon HB", "crayon de bois", "crayon graphite"),
    ("scissors", "I", 1, "ciseaux de bureau", "ciseaux de cuisine", "ciseaux de couture"),
    ("stapler", "I", 1, "agrafeuse de bureau", "agrafeuse electrique", "agrafeuse électrique"),
    ("paper_clips", "I", 1, "trombone a papier", "trombone à papier", "attache parisienne"),
    ("draw", "I", 1, "bloc notes adhesif", "bloc-notes adhésif", "pense bête", "pense-bête"),
    ("calculator", "I", 1, "calculatrice scientifique", "calculatrice financiere", "calculatrice financière"),
    ("backpack", "C", 1, "sac d ecole", "sac d'école", "sac a dos scolaire", "sac à dos scolaire"),
    ("work", "C", 1, "sacoche ordinateur", "porte-documents cuir", "briefcase"),
    ("folder", "C", 1, "chemise cartonnée", "chemise cartonnée", "dossier suspendu", "pochette cartonnée"),
    # ——— Entretien / ménage ———
    ("cleaning", "I", 1, "produits menagers", "produits ménagers", "produits d entretien", "produits d'entretien"),
    ("bleach", "I", 1, "eau de javel", "javel", "eau de javellisant", "chlorine"),
    ("soap", "I", 1, "savon liquide", "savon en barre", "savon de marseille"),
    ("hand_soap", "I", 1, "savon a mains", "savon à mains", "savon mousse"),
    ("shampoo_bottle", "I", 1, "shampooing", "shampoing", "shampooing sec"),
    ("laundry_detergent", "I", 1, "detergent a lessive", "détergent à lessive", "lessive liquide", "lessive en poudre", "pods lessive"),
    ("fabric_softener", "I", 1, "assouplissant", "adoucissant", "feuille assouplissante"),
    ("broom", "I", 1, "balai a plancher", "balai à plancher", "balai-brosse", "balai brosse"),
    ("mop", "I", 1, "vadrouille", "balai a laver", "balai à laver", "serpilliere", "serpillière", "mop"),
    ("sponge", "I", 1, "eponge a vaisselle", "éponge à vaisselle", "tampon a recurer", "tampon à récurer"),
    ("trash_can_kitchen", "C", 1, "poubelle de cuisine", "bac a ordures", "bac à ordures", "conteneur a dechets", "conteneur à déchets"),
    ("recycle_bin", "C", 1, "bac de recyclage", "bac bleu", "bac vert", "bac brun"),
    # ——— Divers fréquents ———
    ("umbrella", "I", 1, "parapluie pliant", "parapluie canne", "parasol"),
    ("key", "I", 1, "cle de maison", "clé de maison", "cle de voiture", "clé de voiture", "trousseau"),
    ("bike_lock", "I", 1, "cadenas", "cadenas de velo", "cadenas de vélo", "antivol"),
    ("locker", "C", 1, "casiers", "casier vestiaire", "locker"),
    ("fire_extinguisher", "I", 2, "extincteur a poudre", "extincteur à poudre", "extincteur CO2", "extincteur a eau", "extincteur à eau"),
    ("toolbox", "C", 2, "coffre a outils", "coffre à outils", "caisse a outils", "caisse à outils", "mallette a outils"),
    ("shopping_basket", "C", 1, "panier d epicerie", "panier d'épicerie", "panier de magasinage"),
    ("shopping_bag", "C", 1, "sac d epicerie", "sac d'épicerie", "sac reutilisable", "sac réutilisable", "sac plastique"),
    ("gift_card", "I", 1, "carte cadeau", "cheque cadeau", "chèque cadeau"),
    ("celebration", "I", 1, "cadeau", "present", "présent", "paquet cadeau"),
    ("potted_plant", "I", 1, "plante d interieur", "plante d'intérieur", "plante verte", "pot de fleurs"),
    ("local_florist", "I", 1, "bouquet", "fleurs coupees", "fleurs coupées", "composition florale"),
    ("pets", "I", 1, "chien", "chiot", "toutou", "chat", "chaton", "minou", "oiseau", "perroquet", "canari"),
]

# Lucide matériels existants — désignations FR usuelles (pas les variantes UI)
_LU_EXTRA = [
    ("lu_air_vent", "I", 1, "bouche d aeration", "bouche d'aération", "grille d aeration", "grille d'aération"),
    ("lu_album", "I", 1, "album photo", "album de photos"),
    ("lu_ambulance", "I", 1, "ambulance", "vehicule d urgence", "véhicule d'urgence"),
    ("lu_amphora", "I", 1, "amphore", "jarre"),
    ("lu_anchor", "I", 1, "ancre", "ancre marine"),
    ("lu_antenna", "I", 1, "antenne", "antenne TV"),
    ("lu_aperture", "I", 1, "diaphragme", "ouverture photo"),
    ("lu_atom", "I", 1, "atome", "modele atomique", "modèle atomique"),
    ("lu_award", "I", 1, "prix", "distinction", "lauriers"),
    ("lu_banana", "I", 1, "banane plantain", "regime de bananes", "régime de bananes"),
    ("lu_bandage", "I", 1, "pansement adhesif", "pansement adhésif", "sparadrap"),
    ("lu_barcode", "I", 1, "code a barres", "code à barres", "code barres"),
    ("lu_battery_full", "I", 1, "batterie pleine", "pile pleine"),
    ("lu_battery_low", "I", 1, "batterie faible", "pile faible"),
    ("lu_battery_medium", "I", 1, "batterie a moitie", "batterie à moitié"),
    ("lu_battery_warning", "I", 1, "alerte batterie", "batterie critique"),
    ("lu_beaker", "I", 1, "becher", "bécher", "verre doseur labo"),
    ("lu_bell", "I", 1, "cloche", "sonnette", "clochette"),
    ("lu_bell_electric", "I", 1, "sonnette electrique", "sonnette électrique", "carillon"),
    ("lu_bell_ring", "I", 1, "sonnerie", "cloche qui sonne"),
    ("lu_biceps_flexed", "I", 1, "muscle", "biceps", "musculation"),
    ("lu_biohazard", "I", 1, "risque biologique", "danger biologique"),
    ("lu_blinds", "I", 1, "store venitien", "store vénitien", "persienne"),
    ("lu_blocks", "I", 1, "blocs", "cubes de construction", "lego"),
    ("lu_bolt", "I", 1, "boulon", "vis boulon"),
    ("lu_bomb", "I", 1, "bombe", "explosif"),
    ("lu_bone", "I", 1, "os", "os a macher", "os à mâcher"),
    ("lu_boom_box", "I", 1, "radiocassette", "boombox", "ghetto blaster"),
    ("lu_bot", "I", 1, "robot", "automate"),
    ("lu_boxes", "C", 1, "cartons", "boites empilees", "boîtes empilées"),
    ("lu_brain", "I", 1, "cerveau", "encephale", "encéphale"),
    ("lu_brick_wall", "I", 1, "mur de briques", "maconnerie", "maçonnerie"),
    ("lu_briefcase_business", "C", 1, "mallette d affaires", "mallette d'affaires"),
    ("lu_bug", "I", 1, "insecte", "bestiole", "cafard"),
    ("lu_bus", "I", 1, "autobus", "autobus urbain"),
    ("lu_bus_front", "I", 1, "bus de face", "face avant d autobus"),
    ("lu_cable_car", "I", 1, "telepherique", "téléphérique", "cable car", "téléphérique"),
    ("lu_cake_slice", "I", 1, "part de gateau", "part de gâteau", "tranche de gateau"),
    ("lu_calculator", "I", 1, "calculette", "machine a calculer", "machine à calculer"),
    ("lu_calendar", "I", 1, "calendrier", "agenda mural"),
    ("lu_candy", "I", 1, "bonbon", "sucrerie", "friandise"),
    ("lu_candy_cane", "I", 1, "sucre d orge", "sucre d'orge", "cane de Noel", "cane de Noël"),
    ("lu_car_front", "I", 1, "auto de face", "calandre"),
    ("lu_car_taxi_front", "I", 1, "taxi", "cab"),
    ("lu_caravan", "I", 1, "caravane", "roulotte"),
    ("lu_cassette_tape", "I", 1, "cassette audio", "K7", "cassette"),
    ("lu_castle", "I", 1, "chateau", "château", "forteresse"),
    ("lu_cctv", "I", 1, "camera de surveillance", "caméra de surveillance", "videosurveillance", "vidéosurveillance"),
    ("lu_chef_hat", "I", 1, "toque", "toque de chef", "chapeau de cuisinier"),
    ("lu_cherry", "I", 1, "cerise", "cerises"),
    ("lu_church", "L", 1, "eglise", "église", "chapelle"),
    ("lu_cigarette", "I", 1, "cigarette", "clope", "tabac"),
    ("lu_circuit_board", "I", 1, "circuit imprime", "circuit imprimé", "carte electronique", "carte électronique"),
    ("lu_citrus", "I", 1, "agrume", "citron", "orange", "lime"),
    ("lu_clapperboard", "I", 1, "clap", "clap de cinema", "clap de cinéma"),
    ("lu_coins", "I", 1, "pieces", "pièces", "monnaie", "pieces de monnaie", "pièces de monnaie"),
    ("lu_concierge_bell", "I", 1, "cloche de reception", "cloche de réception", "cloche d hotel", "cloche d'hôtel"),
    ("lu_cone", "I", 1, "cone de signalisation", "cône de signalisation", "plot"),
    ("lu_construction", "I", 1, "chantier", "travaux", "zone de travaux"),
    ("lu_cooking_pot", "I", 1, "faitout", "marmite", "cocotte"),
    ("lu_croissant", "I", 1, "croissant", "croissant au beurre"),
    ("lu_crown", "I", 1, "couronne", "diademe", "diadème"),
    ("lu_dam", "I", 1, "barrage", "digue"),
    ("lu_database", "I", 1, "base de donnees", "base de données"),
    ("lu_dessert", "I", 1, "dessert", "sucreries"),
    ("lu_diamond", "I", 1, "diamant", "pierre precieuse", "pierre précieuse"),
    ("lu_dice_1", "I", 1, "de", "dé", "de a jouer", "dé à jouer"),
    ("lu_donut", "I", 1, "beignet", "donut", "beigne"),
    ("lu_drafting_compass", "I", 1, "compas de dessin", "compas"),
    ("lu_drama", "I", 1, "masques de theatre", "masques de théâtre"),
    ("lu_drum", "I", 1, "tambour", "batterie musique"),
    ("lu_earth", "I", 1, "planete terre", "planète terre", "globe terrestre"),
    ("lu_egg_fried", "I", 1, "oeuf au plat", "œuf au plat", "oeuf sur le plat"),
    ("lu_eraser", "I", 1, "gomme", "gomme a effacer", "gomme à effacer"),
    ("lu_ethernet_port", "I", 1, "port ethernet", "prise reseau", "prise réseau", "RJ45"),
    ("lu_factory", "L", 1, "usine", "fabrique", "manufacture"),
    ("lu_feather", "I", 1, "plume", "plume d oiseau", "plume d'oiseau"),
    ("lu_ferris_wheel", "I", 1, "grande roue", "roue de parc"),
    ("lu_fire_extinguisher", "I", 1, "extincteur portatif", "extincteur incendie"),
    ("lu_forklift", "I", 1, "chariot elevateur", "chariot élévateur", "lift"),
    ("lu_fuel", "I", 1, "essence", "carburant", "diesel", "pompe a essence", "pompe à essence"),
    ("lu_gamepad", "I", 1, "manette de jeu", "pad", "controleur de jeu", "contrôleur de jeu"),
    ("lu_gavel", "I", 1, "marteau de juge", "maillet de president", "maillet de président"),
    ("lu_grape", "I", 1, "raisin", "grappe de raisin"),
    ("lu_headset", "I", 1, "casque micro", "micro casque", "casque telephonique", "casque téléphonique"),
    ("lu_heart", "I", 1, "coeur", "cœur"),
    ("lu_heater", "I", 1, "radiateur", "chaufferette", "convecteur", "plinthe chauffante"),
    ("lu_hop", "I", 1, "houblon"),
    ("lu_ice_cream_bowl", "I", 1, "coupe de glace", "creme glacee", "crème glacée"),
    ("lu_inbox", "I", 1, "boite de reception", "boîte de réception", "courrier entrant"),
    ("lu_joystick", "I", 1, "joystick", "manche"),
    ("lu_lamp_ceiling", "I", 1, "plafonnier", "luminaire de plafond"),
    ("lu_lamp_wall_down", "I", 1, "applique murale", "applique"),
    ("lu_lamp_wall_up", "I", 1, "applique vers le haut"),
    ("lu_laptop_minimal", "I", 1, "ordinateur portable fin", "ultrabook"),
    ("lu_leafy_green", "I", 1, "legumes verts", "légumes verts", "salade verte", "laitue"),
    ("lu_luggage", "C", 1, "bagages", "valise de voyage"),
    ("lu_magnet", "I", 1, "aimant", "magnet", "aimant frigo"),
    ("lu_mailbox", "I", 1, "boite aux lettres", "boîte aux lettres", "boite a lettres", "boîte à lettres"),
    ("lu_megaphone", "I", 1, "megaphone", "mégaphone", "porte voix", "porte-voix"),
    ("lu_mic_vocal", "I", 1, "micro de chant", "microphone scene", "microphone scène"),
    ("lu_microchip", "I", 1, "puce electronique", "puce électronique", "circuit integre", "circuit intégré"),
    ("lu_microscope", "I", 1, "microscope", "microscope optique"),
    ("lu_mountain", "I", 1, "montagne", "sommet", "massif"),
    ("lu_mountain_snow", "I", 1, "montagne enneigee", "montagne enneigée"),
    ("lu_paint_roller", "I", 1, "rouleau a peindre", "rouleau à peindre"),
    ("lu_paintbrush_vertical", "I", 1, "pinceau", "pinceau plat"),
    ("lu_parking_meter", "I", 1, "parcometre", "parcomètre", "horodateur"),
    ("lu_pencil", "I", 1, "crayon a papier", "crayon à papier", "portemine"),
    ("lu_phone", "I", 1, "telephone", "téléphone", "combiné"),
    ("lu_pickaxe", "I", 1, "pioche", "pic"),
    ("lu_pill_bottle", "I", 1, "flacon de medicaments", "flacon de médicaments", "pot de pilules"),
    ("lu_pipette", "I", 1, "pipette", "compte gouttes", "compte-gouttes"),
    ("lu_plane_landing", "I", 1, "atterrissage", "avion a l atterrissage"),
    ("lu_plane_takeoff", "I", 1, "decollage", "décollage", "avion au decollage"),
    ("lu_pocket_knife", "I", 1, "couteau de poche", "canif", "couteau suisse"),
    ("lu_podcast", "I", 1, "balado", "podcast"),
    ("lu_popcorn", "I", 1, "mais souffle", "maïs soufflé", "pop corn", "popcorn"),
    ("lu_projector", "I", 1, "projecteur", "videoprojecteur", "vidéoprojecteur"),
    ("lu_radar", "I", 1, "radar", "ecran radar", "écran radar"),
    ("lu_radio_receiver", "I", 1, "recepteur radio", "récepteur radio", "tuner"),
    ("lu_radio_tower", "I", 1, "antenne relais", "tour radio", "emetteur", "émetteur"),
    ("lu_rocket", "I", 1, "fusee", "fusée", "lanceur"),
    ("lu_rocking_chair", "I", 1, "berceuse", "chaise berceuse", "rocking chair"),
    ("lu_roller_coaster", "I", 1, "montagnes russes", "rollercoaster"),
    ("lu_sailboat", "I", 1, "voilier", "bateau a voile", "bateau à voile", "deriveur", "dériveur"),
    ("lu_satellite", "I", 1, "satellite", "satelite"),
    ("lu_satellite_dish", "I", 1, "antenne parabolique", "parabole", "dish"),
    ("lu_scan_barcode", "I", 1, "lecteur de code barres", "scanneur code a barres", "scanneur code à barres"),
    ("lu_shell", "I", 1, "coquillage", "coquille"),
    ("lu_ship_wheel", "I", 1, "barre de bateau", "gouvernail", "roue de navire"),
    ("lu_shopping_basket", "C", 1, "panier de magasinage", "panier d epicerie", "panier d'épicerie"),
    ("lu_shrub", "I", 1, "arbuste", "buisson"),
    ("lu_signpost", "I", 1, "poteau indicateur", "panneau directionnel"),
    ("lu_signpost_big", "I", 1, "grand panneau", "panneau routier"),
    ("lu_siren", "I", 1, "sirene", "sirène", "gyrophare"),
    ("lu_spray_can", "I", 1, "bombe aerosol", "bombe aérosol", "bombe de peinture"),
    ("lu_stethoscope", "I", 1, "stethoscope", "stéthoscope"),
    ("lu_swatch_book", "I", 1, "nuancier", "catalogue de couleurs"),
    ("lu_tent_tree", "I", 1, "hamac tente", "tente suspendue"),
    ("lu_tractor", "I", 1, "tracteur", "tracteur agricole"),
    ("lu_train_track", "I", 1, "voie ferree", "voie ferrée", "rails"),
    ("lu_trash", "C", 1, "poubelle", "corbeille", "bac a ordures", "bac à ordures"),
    ("lu_tree_deciduous", "I", 1, "arbre feuillu", "feuillu"),
    ("lu_tree_palm", "I", 1, "palmier", "palmier d interieur", "palmier d'intérieur"),
    ("lu_tree_pine", "I", 1, "sapin", "epinglette", "épinette", "conifere", "conifère"),
    ("lu_volleyball", "I", 1, "ballon de volley", "volley", "volleyball"),
    ("lu_wallet_cards", "I", 1, "porte cartes", "porte-cartes", "etui cartes", "étui cartes"),
    ("lu_wallet_minimal", "I", 1, "portefeuille mince", "slim wallet"),
    ("lu_waves_ladder", "I", 1, "echelle de piscine", "échelle de piscine", "echelle de quai", "échelle de quai"),
]

ENRICH.extend(_LU_EXTRA)

# Fix accidental typo in lu_blinds if present in list above
ENRICH = [
    t if t[0] != "lu_blinds" else ("lu_blinds", "I", 1, "store venitien", "store vénitien", "persienne")
    for t in ENRICH
]


def domain_of(key: str) -> str:
    rules = [
        ("cuisine", "fridge oven microwave kettle toaster dishwasher coffee tea wine beer milk egg pasta rice oil knife blender vacuum freezer pantry soup chocolate honey jam sauce bread cheese meat chicken fish wash iron air local_cafe ketchup soda".split()),
        ("outillage", "drill hammer wrench screwdriver pliers saw shovel axe tool build tape level ladder flashlight extension paint toolbox handyman".split()),
        ("electronique", "laptop phone tablet monitor tv printer router battery charger cable usb wifi bluetooth headphones speaker camera gamepad keyboard mouse hard_drive sd_card remote desktop computer smartphone headset bluetooth_speaker videocam".split()),
        ("mobilier", "chair table bed sofa desk lamp shelf cabinet door closet wardrobe curtain blinds inventory drawer safe mirror bathtub toilet shower weekend laundry_basket".split()),
        ("vetements", "shirt shoe boot pants dress coat hat glove scarf apparel jewelry watch wallet belt shoes boots running hiking_boots".split()),
        ("outdoor", "tent hiking sleeping backpack bike camp tent compass binoculars yoga dumbbell sports soccer tennis badminton skateboard ski helmet surfboard scooter swim".split()),
        ("transport", "car bus train truck plane ship bike motorcycle stroller directions_ local_shipping flight scooter".split()),
        ("sante", "pill syringe bandage medical baby wheelchair hearing thermometer first_aid crib child stethoscope disinfectant nail".split()),
        ("bureau", "book pen pencil notebook paperclip printer stapler scissors calculator folder draw menu_book backpack work".split()),
        ("entretien", "vacuum broom mop sponge bleach soap detergent laundry trash recycle cleaning dustpan hamper fabric_softener shampoo".split()),
    ]
    for dom, toks in rules:
        if any(t in key for t in toks):
            return dom
    if key.startswith(("lu_", "ta_")):
        return "concepts_lucide"
    return "divers"


def nature_of(term: str) -> str:
    t = term.casefold()
    qc = ("tuque", "cell", "laveuse", "sécheuse", "secheuse", "magasiner", "épicerie", "epicerie",
          "cabane a sucre", "thermopompe", "thermo pompe", "corde d'extension", "corde d extension",
          "frigidaire", "char", "liquide douce", "liqueur douce", "dépanneur", "depanneur", "BIXI",
          "mitaines", "hardes", "chandail")
    if any(x in t for x in qc):
        return "regional_qc"
    if any(x in t for x in ("nespresso", "iphone", "macbook", "dyson", "roomba", "osprey", "dewalt",
                             "makita", "milwaukee", "gopro", "airpods", "xbox", "playstation",
                             "homepod", "fitbit", "sorel", "maglite", "magsafe", "chromebook", "galaxy")):
        return "commercial"
    if " " in t or "-" in t:
        return "compound"
    if any(x in t for x in ("electrique", "électrique", "numerique", "numérique", "professionnel",
                             "technique", "encastrable", "pyrolyse", "percussion")):
        return "technical"
    return "synonym_or_familiar"


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    cat_keys = set(re.findall(r"'([a-z0-9_]+)':\s*Icons\.", CATALOG.read_text(encoding="utf-8")))
    before_n = len(re.findall(r"InventoryIconEntry\(", DICT.read_text(encoding="utf-8")))
    before_terms = {
        t.casefold()
        for _, t in re.findall(r"iconKey: '([^']+)', term: '([^']*)'", DICT.read_text(encoding="utf-8"))
    }

    # Existing term -> key from current dict (for collision avoidance)
    term_owner = {
        t.casefold(): k
        for k, t in re.findall(r"iconKey: '([^']+)', term: '([^']*)'", DICT.read_text(encoding="utf-8"))
    }

    marker = "# ——— V4-09-c8 lexical enrichment ———"
    gen = GEN.read_text(encoding="utf-8")
    if marker in gen:
        # remove previous c8 block for idempotent re-run
        gen = re.sub(
            rf"\n    {re.escape(marker)}.*?(?=\n\])",
            "\n",
            gen,
            count=1,
            flags=re.S,
        )

    added_rows: list[tuple] = []
    skipped_collision = []
    skipped_dup = []
    skipped_missing_key = []
    new_assoc: list[tuple[str, str, str, str]] = []  # key, term, domain, nature

    for row in ENRICH:
        key, ptype, boost, *terms = row
        if key not in cat_keys:
            skipped_missing_key.append(key)
            continue
        kept = []
        for term in terms:
            tn = term.strip()
            if not tn:
                continue
            low = tn.casefold()
            if low in before_terms and term_owner.get(low) == key:
                skipped_dup.append((key, tn))
                continue
            if low in term_owner and term_owner[low] != key:
                skipped_collision.append((tn, term_owner[low], key))
                continue
            # reserve
            term_owner[low] = key
            before_terms.add(low)
            kept.append(tn)
            new_assoc.append((key, tn, domain_of(key), nature_of(tn)))
        if kept:
            added_rows.append((key, ptype, boost, *kept))

    lines = [f"    {marker}"]
    for row in added_rows:
        key, ptype, boost, *terms = row
        pref = "None" if ptype is None else f'"{ptype}"'
        terms_s = ", ".join(json.dumps(t, ensure_ascii=False) for t in terms)
        lines.append(f'    ("{key}", {pref}, {boost}, {terms_s}),')

    block = "\n" + "\n".join(lines) + "\n"
    if "\n]\n\nOUT =" not in gen:
        raise SystemExit("OUT marker missing")
    GEN.write_text(gen.replace("\n]\n\nOUT =", block + "]\n\nOUT ="), encoding="utf-8")

    subprocess.check_call(["python", str(GEN)], cwd=str(ROOT))
    after_text = DICT.read_text(encoding="utf-8")
    after_n = len(re.findall(r"InventoryIconEntry\(", after_text))
    after_by = defaultdict(list)
    for k, t in re.findall(r"iconKey: '([^']+)', term: '([^']*)'", after_text):
        after_by[k].append(t)

    # releve
    rel = ["icon_key\tterm\tdomain\tnature"]
    for key, term, dom, nat in sorted(new_assoc, key=lambda x: (x[2], x[0], x[1])):
        # only keep if present in generated dict
        if any(t.casefold() == term.casefold() for t in after_by.get(key, [])):
            rel.append(f"{key}\t{term}\t{dom}\t{nat}")
    (OUT / "releve-nouvelles-associations.tsv").write_text("\n".join(rel) + "\n", encoding="utf-8")

    stats = {
        "before_entries": before_n,
        "after_entries": after_n,
        "delta_entries": after_n - before_n,
        "enrich_rows_added": len(added_rows),
        "terms_proposed": sum(len(r) - 3 for r in added_rows),
        "terms_in_releve": len(rel) - 1,
        "skipped_collision": len(skipped_collision),
        "skipped_dup": len(skipped_dup),
        "skipped_missing_key": sorted(set(skipped_missing_key)),
        "collision_sample": skipped_collision[:25],
        "by_domain": dict(Counter(d for _, _, d, _ in new_assoc)),
        "by_nature": dict(Counter(n for _, _, _, n in new_assoc)),
        "keys_enriched": len({k for k, *_ in added_rows}),
        "catalog_keys": len(cat_keys),
        "keys_with_lexicon_after": len(after_by),
        "keys_still_without": sorted(cat_keys - set(after_by)),
    }
    (OUT / "enrichissement-stats.json").write_text(
        json.dumps(stats, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    print(json.dumps(stats, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
