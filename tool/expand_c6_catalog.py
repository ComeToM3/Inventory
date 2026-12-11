#!/usr/bin/env python3
"""V4-09-c6 — expansion massive catalogue + lexique (Lucide ISC, commercial OK)."""

from __future__ import annotations

import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUCIDE = ROOT / "assets" / "icons" / "lucide"
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
DICT_GEN = ROOT / "tool" / "gen_icon_dictionary.py"
LUCIDE_CDN = "https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{}.svg"

# (inventory_key, lucide_stem, type L|C|I, boost, terms...)
# Uniquement nouveaux concepts OU remplacements stem pour précision.
# Les clés historiques existantes sont préservées ; on ajoute massivement.

NEW: list[tuple] = []


def add(key: str, stem: str, typ: str, boost: int, *terms: str) -> None:
    NEW.append((key, stem, typ, boost, *terms))


# ——— Habitat / pièces ———
add("attic_space", "warehouse", "L", 1, "grenier", "combles", "attic")
add("basement_cellar", "basement", "L", 1, "cave a vin", "cave à vin", "cellier")
add("closet", "door-closed", "L", 1, "placard mural", "closet", "garde-robe murale")
add("mudroom", "footprints", "L", 1, "vestibule", "mudroom", "entree boue", "entrée boue")
add("laundry_room", "washing-machine", "L", 2, "buanderie", "salle de lavage", "laundry room")
add("nursery", "baby", "L", 1, "chambre bebe", "chambre bébé", "nursery")
add("office_room", "briefcase", "L", 1, "bureau piece", "bureau pièce", "home office")
add("guest_room", "bed-double", "L", 1, "chambre d amis", "chambre d'amis", "guest room")
add("utility_room", "wrench", "L", 0, "local technique", "utility room")
add("rooftop", "building-2", "L", 0, "toit terrasse", "toit-terrasse", "rooftop")
add("porch", "home", "L", 1, "porche", "veranda ouverte", "porch")
add("conservatory", "flower-2", "L", 1, "jardin d hiver", "jardin d'hiver", "conservatory")
add("workshop_room", "anvil", "L", 1, "atelier piece", "atelier pièce", "workshop room")
add("server_closet", "server", "L", 1, "local serveur", "baie technique")
add("pantry_room", "package", "L", 2, "garde manger piece", "garde-manger pièce")

# ——— Mobilier ———
add("bookshelf", "library", "C", 2, "bibliotheque", "bibliothèque", "bookshelf", "etagere a livres", "étagère à livres")
add("wardrobe", "shirt", "C", 2, "armoire a vetements", "armoire à vêtements", "wardrobe", "penderie armoire")
add("nightstand", "lamp-desk", "I", 1, "table de chevet", "nightstand", "chevet")
add("dresser_chest", "layout-panel-top", "C", 1, "commode a tiroirs", "commode à tiroirs", "dresser")
add("coffee_table", "table", "I", 1, "table basse", "coffee table")
add("side_table", "table-2", "I", 0, "bout de canape", "bout de canapé", "side table")
add("dining_chair", "armchair", "I", 1, "chaise de salle a manger", "chaise de salle à manger")
add("recliner", "sofa", "I", 1, "fauteuil inclinable", "recliner", "lazy boy")
add("ottoman", "box", "I", 0, "pouf", "ottoman", "repose pieds", "repose-pieds")
add("bean_bag", "bean", "I", 0, "fauteuil poire", "bean bag", "pouf geant", "pouf géant")
add("bar_stool", "milestone", "I", 1, "tabouret de bar", "bar stool")
add("bench_seat", "rows-3", "I", 1, "banc assise", "bench", "banquette")
add("folding_table", "table", "I", 1, "table pliante", "folding table")
add("folding_chair", "armchair", "I", 1, "chaise pliante", "folding chair")
add("hanging_shelf", "panel-top", "C", 0, "etagere suspendue", "étagère suspendue")
add("tv_stand", "tv", "I", 1, "meuble tele", "meuble télé", "tv stand", "meuble tv")
add("media_console", "speaker", "I", 1, "meuble multimedia", "meuble multimédia", "media console")
add("filing_cabinet", "archive", "C", 1, "classeurs metalliques", "classeurs métalliques")
add("locker", "lock", "C", 1, "casier", "locker", "casier vestiaire")
add("shoe_rack", "footprints", "C", 1, "range chaussures", "range-chaussures", "shoe rack")
add("coat_rack", "hanger", "I", 1, "porte manteau sur pied", "porte-manteau sur pied", "coat rack")
add("umbrella_stand", "umbrella", "I", 0, "porte parapluie", "porte-parapluie")
add("magazine_rack", "newspaper", "C", 0, "porte revues", "porte-revues", "magazine rack")
add("wine_rack", "wine", "C", 1, "casier a vin", "casier à vin", "wine rack")
add("display_cabinet", "glass-water", "C", 1, "vitrine", "display cabinet", "vaisselier")
add("sideboard", "layout-dashboard", "C", 1, "buffet bas", "sideboard", "enfilade")
add("china_cabinet", "utensils", "C", 1, "argenterie meuble", "china cabinet")
add("changing_table", "baby", "I", 1, "table a langer", "table à langer", "changing table")
add("crib_bed", "bed", "I", 2, "berceau", "lit bebe", "lit bébé", "crib")
add("bunk_beds", "bed-double", "I", 1, "lits superposes", "lits superposés", "bunk beds")
add("murphy_bed", "bed", "I", 0, "lit escamotable", "murphy bed")
add("headboard", "panel-top", "I", 0, "tete de lit", "tête de lit", "headboard")
add("mattress", "bed", "I", 1, "matelas", "mattress")
add("pillow", "cloud", "I", 1, "oreiller", "pillow", "traversin")
add("blanket", "layers", "I", 1, "couverture", "blanket", "jeté", "jete")
add("duvet_cover", "square", "I", 0, "housse de couette", "duvet cover")
add("sheet_set", "sheet", "I", 0, "draps", "sheet set", "parure de lit")
add("curtain_rod", "minus", "I", 0, "tringle a rideaux", "tringle à rideaux")
add("room_divider", "separator-vertical", "I", 0, "separateur de piece", "séparateur de pièce", "paravent")
add("floor_lamp", "lamp-floor", "I", 1, "lampadaire", "floor lamp")
add("desk_lamp", "lamp-desk", "I", 1, "lampe de bureau", "desk lamp")
add("chandelier", "chandelier", "I", 1, "lustre", "chandelier")
add("wall_sconce", "lightbulb", "I", 0, "applique murale", "sconce")
add("ceiling_fan", "fan", "I", 1, "ventilateur de plafond", "ceiling fan")
add("rug", "square-dashed", "I", 1, "tapis", "rug", "carpet")
add("doormat", "footprints", "I", 0, "paillasson", "doormat")
add("mirror_full", "scan", "I", 1, "miroir en pied", "psyché miroir", "full length mirror")
add("wall_clock", "clock", "I", 1, "horloge murale", "wall clock")
add("picture_frame", "frame", "I", 1, "cadre photo", "picture frame", "encadrement")
add("poster_art", "image", "I", 0, "poster", "affiche murale")
add("vase", "flower", "I", 1, "vase", "vase a fleurs", "vase à fleurs")
add("candle_holder", "candle", "I", 0, "bougeoir", "candle holder", "chandelier bougeoir")
add("candle", "candle", "I", 1, "bougie", "candle", "bougie parfumee", "bougie parfumée")
add("diffuser", "wind", "I", 0, "diffuseur", "diffuseur d huile", "diffuseur d'huile")
add("incense", "flame", "I", 0, "encens", "incense")
add("plant_stand", "sprout", "I", 0, "support a plantes", "support à plantes", "plant stand")
add("aquarium", "fish", "I", 1, "aquarium", "bac a poissons", "bac à poissons")
add("terrarium", "leaf", "I", 0, "terrarium")
add("bird_cage", "bird", "I", 0, "cage a oiseaux", "cage à oiseaux", "bird cage")
add("pet_bed", "dog", "I", 1, "panier pour chien", "lit pour chat", "pet bed")
add("litter_box", "cat", "I", 1, "litiere", "litière", "litter box")
add("pet_carrier", "dog", "C", 1, "cage de transport", "pet carrier", "transporteur animal")
add("leash", "link", "I", 0, "laisse", "leash")
add("pet_bowl", "bowl", "I", 1, "gamelle", "pet bowl", "ecuelle", "écuelle")

# ——— Cuisine / électro ———
add("range_hood", "wind", "I", 1, "hotte", "hotte de cuisine", "range hood")
add("induction_cooktop", "flame", "I", 1, "plaque a induction", "plaque à induction", "induction")
add("gas_stove", "flame", "I", 1, "cuisiniere a gaz", "cuisinière à gaz", "gas stove")
add("rice_cooker", "soup", "I", 1, "cuiseur a riz", "cuiseur à riz", "rice cooker")
add("slow_cooker", "pot", "I", 1, "mijoteuse electrique", "mijoteuse électrique", "slow cooker")
add("pressure_cooker", "pot", "I", 1, "autocuiseur", "cocotte minute", "pressure cooker")
add("air_fryer", "flame", "I", 2, "friteuse a air", "friteuse à air", "air fryer")
add("deep_fryer", "flame", "I", 1, "friteuse", "deep fryer")
add("waffle_iron", "square", "I", 1, "gaufrier", "waffle iron")
add("sandwich_press", "sandwich", "I", 0, "appareil a panini", "appareil à panini", "sandwich press")
add("juicer", "cup-soda", "I", 1, "extracteur de jus", "juicer", "centrifugeuse")
add("espresso_machine", "coffee", "I", 2, "machine espresso", "espresso machine")
add("french_press", "coffee", "I", 1, "cafetiere a piston", "cafetière à piston", "french press")
add("milk_frother", "cup-soda", "I", 0, "mousseur a lait", "mousseur à lait", "milk frother")
add("water_filter", "droplets", "I", 1, "filtre a eau", "filtre à eau", "carafe filtrante")
add("ice_maker", "snowflake", "I", 1, "machine a glacons", "machine à glaçons", "ice maker")
add("sous_vide", "thermometer", "I", 0, "cuiseur sous vide", "sous vide")
add("food_processor", "blend", "I", 1, "robot multifonction", "food processor")
add("stand_mixer", "blend", "I", 1, "batteur sur socle", "stand mixer", "kitchenaid")
add("hand_mixer", "blend", "I", 0, "batteur a main", "batteur à main", "hand mixer")
add("immersion_blender", "blend", "I", 0, "mixeur plongeant", "immersion blender")
add("mandoline", "utensils", "I", 0, "mandoline cuisine", "mandoline")
add("peeler", "carrot", "I", 0, "econome", "économe", "peeler")
add("can_opener", "circle", "I", 0, "ouvre boite", "ouvre-boîte", "can opener")
add("corkscrew", "wine", "I", 0, "tire bouchon", "tire-bouchon", "corkscrew")
add("bottle_opener", "beer", "I", 0, "decapsuleur", "décapsuleur", "bottle opener")
add("garlic_press", "utensils", "I", 0, "presse ail", "presse-ail")
add("grater", "grid-3x3", "I", 0, "rape", "râpe", "grater")
add("colander", "circle-dashed", "I", 0, "passoire", "colander")
add("measuring_cup", "cup-soda", "I", 0, "tasse a mesurer", "tasse à mesurer", "measuring cup")
add("measuring_spoons", "utensils", "I", 0, "cuilleres doseuses", "cuillères doseuses")
add("rolling_pin", "minus", "I", 0, "rouleau a patisserie", "rouleau à pâtisserie", "rolling pin")
add("baking_sheet", "square", "I", 0, "plaque de cuisson", "baking sheet", "tole a biscuit", "tôle à biscuit")
add("muffin_tin", "layout-grid", "I", 0, "moule a muffins", "moule à muffins")
add("cake_pan", "cake", "I", 0, "moule a gateau", "moule à gâteau")
add("loaf_pan", "sandwich", "I", 0, "moule a pain", "moule à pain")
add("pie_dish", "circle", "I", 0, "plat a tarte", "plat à tarte")
add("casserole_dish", "utensils-crossed", "I", 0, "plat a gratin", "plat à gratin")
add("dutch_oven", "pot", "I", 1, "cocotte en fonte", "dutch oven")
add("skillet", "flame", "I", 1, "poele en fonte", "poêle en fonte", "skillet")
add("wok", "flame", "I", 1, "wok")
add("saucepan", "pot", "I", 1, "casserole", "saucepan")
add("stockpot", "pot", "I", 1, "faitout", "stockpot", "marmite")
add("steamer_basket", "soup", "I", 0, "panier vapeur", "steamer")
add("ladle", "soup", "I", 0, "louche", "ladle")
add("spatula", "utensils", "I", 0, "maryse", "spatule", "spatula")
add("whisk", "wind", "I", 0, "fouet", "whisk")
add("tongs", "utensils", "I", 0, "pinces de cuisine", "tongs")
add("cutting_board_wood", "square", "I", 0, "planche en bois", "wooden board")
add("knife_block", "utensils", "I", 1, "bloc a couteaux", "bloc à couteaux", "knife block")
add("chef_knife", "utensils", "I", 1, "couteau de chef", "chef knife")
add("bread_knife", "sandwich", "I", 0, "couteau a pain", "couteau à pain")
add("paring_knife", "utensils", "I", 0, "couteau d office", "couteau d'office")
add("kitchen_scale_digital", "scale", "I", 1, "balance digitale cuisine")
add("timer_kitchen", "timer", "I", 0, "minuteur", "timer cuisine")
add("thermometer_meat", "thermometer", "I", 0, "thermometre a viande", "thermomètre à viande")
add("oven_mitt", "hand", "I", 0, "manique", "mitt", "gant de four")
add("apron", "shirt", "I", 0, "tablier", "apron")
add("dish_rack", "layout-grid", "C", 0, "egouttoir", "égouttoir", "dish rack")
add("trash_can_kitchen", "trash-2", "C", 1, "poubelle de cuisine", "kitchen trash")
add("compost_bin", "leaf", "C", 1, "composteur", "bac a compost", "bac à compost")
add("spice_rack", "layout-grid", "C", 1, "epicerie range", "épicerie range", "spice rack", "range epices", "range-épices")
add("utensil_holder", "utensils", "C", 0, "pot a ustensiles", "pot à ustensiles")
add("paper_towel_holder", "roll", "I", 0, "porte essuie tout", "porte-essuie-tout")
add("salt_pepper", "shakers", "I", 0, "saliere", "salière", "poivriere", "poivrière")

# ——— Consommables alimentaires ———
add("flour", "wheat", "I", 1, "farine", "flour")
add("sugar_brown", "cube", "I", 0, "cassonade", "brown sugar", "sucre brun")
add("salt", "shakers", "I", 1, "sel", "salt", "sel de mer")
add("pepper", "shakers", "I", 1, "poivre", "pepper", "poivre noir")
add("vinegar", "droplet", "I", 1, "vinaigre", "vinegar")
add("soy_sauce", "droplet", "I", 0, "sauce soya", "sauce soja", "soy sauce")
add("ketchup", "droplet", "I", 0, "ketchup")
add("mustard", "droplet", "I", 0, "moutarde", "mustard")
add("mayonnaise", "droplet", "I", 0, "mayonnaise", "mayo")
add("hot_sauce", "flame", "I", 0, "sauce piquante", "hot sauce", "sriracha")
add("broth", "soup", "I", 0, "bouillon", "broth", "consomme", "consommé")
add("beans_dry", "bean", "I", 1, "haricots secs", "legumineuses", "légumineuses", "lentilles")
add("nuts", "nut", "I", 1, "noix", "nuts", "amandes", "noisettes", "cajou")
add("seeds_food", "sprout", "I", 0, "graines alimentaires", "chia", "lin", "sesame", "sésame")
add("oatmeal", "wheat", "I", 1, "avoine", "oatmeal", "flocons")
add("granola", "wheat", "I", 0, "granola", "muesli")
add("bread_loaf", "sandwich", "I", 1, "miche de pain", "pain tranché", "pain tranche")
add("tortilla", "circle", "I", 0, "tortilla", "wrap")
add("pasta_sauce", "soup", "I", 0, "sauce tomate", "sauce a pates", "sauce à pâtes")
add("pesto", "leaf", "I", 0, "pesto")
add("hummus", "bean", "I", 0, "hummus", "houmous")
add("yogurt_cup", "cup-soda", "I", 0, "yogourt nature", "yogurt cup")
add("cheese_block", "milk", "I", 1, "fromage en bloc", "cheddar", "mozarella", "mozzarella")
add("butter_block", "milk", "I", 0, "beurre en pain", "stick of butter")
add("cream_cheese", "milk", "I", 0, "fromage a la creme", "fromage à la crème")
add("eggs_carton", "egg", "I", 1, "boite d oeufs", "boîte d'œufs", "carton d oeufs")
add("bacon", "beef", "I", 0, "bacon", "lardons")
add("sausage", "beef", "I", 0, "saucisse", "sausage", "saucisson")
add("chicken_meat", "drumstick", "I", 1, "poulet", "chicken", "volaille")
add("beef_meat", "beef", "I", 1, "boeuf", "bœuf", "beef", "steak")
add("pork_meat", "beef", "I", 0, "porc", "pork", "cotelette", "côtelette")
add("fish_fillet", "fish", "I", 1, "filet de poisson", "saumon", "tilapia")
add("shrimp", "fish", "I", 0, "crevettes", "shrimp", "crevette")
add("tofu", "square", "I", 0, "tofu")
add("frozen_pizza", "pizza", "I", 0, "pizza surgelee", "pizza surgelée")
add("ice_cream_tub", "ice-cream-cone", "I", 1, "creme glacee", "crème glacée", "bac de creme glacee")
add("frozen_veggies", "carrot", "I", 0, "legumes surgeles", "légumes surgelés")
add("juice_bottle", "cup-soda", "I", 1, "jus", "juice", "jus d orange", "jus d'orange")
add("soda_can", "cup-soda", "I", 0, "soda", "boisson gazeuse", "canette")
add("sparkling_water", "droplets", "I", 0, "eau gazeuse", "sparkling water", "perrier")
add("energy_drink", "zap", "I", 0, "boisson energetique", "boisson énergétique")
add("protein_powder", "dumbbell", "I", 0, "proteine en poudre", "protéine en poudre", "whey")
add("vitamin", "pill", "I", 0, "vitamines", "supplements", "suppléments")
add("baby_food", "baby", "I", 0, "puree bebe", "purée bébé", "baby food")
add("pet_food", "dog", "I", 1, "nourriture pour chien", "croquettes", "pet food", "pate pour chat", "pâtée pour chat")
add("cat_litter", "cat", "I", 0, "litiere pour chat", "litière pour chat")

# ——— Salle de bain / soin ———
add("shampoo_bottle", "droplet", "I", 1, "shampooing", "shampoo")
add("conditioner", "droplet", "I", 0, "revitalisant", "conditioner", "apres shampooing", "après-shampooing")
add("body_wash", "droplet", "I", 0, "gel douche", "body wash")
add("hand_soap", "droplet", "I", 1, "savon a mains", "savon à mains", "hand soap")
add("lotion", "droplet", "I", 0, "lotion", "creme hydratante", "crème hydratante")
add("sunscreen", "sun", "I", 0, "ecran solaire", "écran solaire", "sunscreen")
add("deodorant_stick", "cylinder", "I", 0, "desodorisant corporel", "déodorant")
add("razor", "blade", "I", 1, "rasoir", "razor")
add("shaving_cream", "droplet", "I", 0, "creme a raser", "crème à raser")
add("hair_dryer", "wind", "I", 1, "seche cheveux", "sèche-cheveux", "hair dryer")
add("hair_straightener", "minus", "I", 0, "fer a lisser", "fer à lisser")
add("curling_iron", "wind", "I", 0, "fer a friser", "fer à friser")
add("hairbrush", "brush", "I", 0, "brosse a cheveux", "brosse à cheveux")
add("comb", "minus", "I", 0, "peigne", "comb")
add("nail_clipper", "scissors", "I", 0, "coupe ongles", "coupe-ongles")
add("tweezers", "move-vertical", "I", 0, "pince a epiler", "pince à épiler")
add("cotton_swabs", "minus", "I", 0, "cotons tiges", "cotons-tiges", "q tips")
add("cotton_pads", "circle", "I", 0, "disques de coton", "cotton pads")
add("toilet_paper", "roll", "I", 1, "papier hygienique", "papier hygiénique", "toilet paper")
add("tissue_box", "box", "I", 0, "boite de mouchoirs", "boîte de mouchoirs")
add("towel_bath", "layers", "I", 1, "serviette de bain", "bath towel")
add("washcloth", "square", "I", 0, "debarbouillette", "débarbouillette", "washcloth")
add("bath_mat", "square-dashed", "I", 0, "tapis de bain", "bath mat")
add("shower_curtain", "panel-top", "I", 0, "rideau de douche", "shower curtain")
add("plunger", "circle", "I", 0, "ventouse debouchage", "ventouse débouchage", "plunger")
add("toilet_brush", "brush", "I", 0, "brosse a toilette", "brosse à toilette")
add("scale_bathroom", "scale", "I", 1, "balance salle de bain")
add("makeup_kit", "sparkles", "I", 0, "maquillage", "makeup", "trousse de maquillage")
add("perfume", "sparkles", "I", 0, "parfum", "perfume", "eau de toilette")
add("contact_lenses", "eye", "I", 0, "lentilles", "contact lenses")
add("hearing_aid", "ear", "I", 0, "prothese auditive", "prothèse auditive", "hearing aid")
add("thermometer_oral", "thermometer", "I", 0, "thermometre", "thermomètre")
add("blood_pressure", "heart-pulse", "I", 0, "tensiometre", "tensiomètre")
add("pulse_oximeter", "activity", "I", 0, "oxymetre", "oxymètre")
add("heating_pad", "flame", "I", 0, "coussin chauffant", "heating pad")
add("ice_pack", "snowflake", "I", 0, "compresse froide", "ice pack")
add("crutches", "accessibility", "I", 0, "bequilles", "béquilles", "crutches")
add("wheelchair", "accessibility", "I", 1, "fauteuil roulant", "wheelchair")
add("cane_walking", "person-standing", "I", 0, "canne", "walking cane")

# ——— Entretien / ménage ———
add("mop", "brush", "I", 1, "vadrouille", "mop", "balai a laver", "balai à laver")
add("dustpan", "square", "I", 0, "pelle a poussiere", "pelle à poussière", "dustpan")
add("duster", "wind", "I", 0, "plumeau", "duster")
add("microfiber_cloth", "square", "I", 0, "chiffon microfibre", "microfiber")
add("bleach", "droplet", "I", 0, "eau de javel", "bleach", "javel")
add("disinfectant", "sparkles", "I", 0, "desinfectant", "désinfectant")
add("glass_cleaner", "droplet", "I", 0, "nettoyeur a vitres", "nettoyeur à vitres", "windex")
add("floor_cleaner", "droplet", "I", 0, "nettoyeur pour planchers", "floor cleaner")
add("dishwasher_pods", "disc", "I", 0, "pastilles lave vaisselle", "pastilles lave-vaisselle")
add("dryer_sheets", "wind", "I", 0, "feuilles assouplissantes", "dryer sheets")
add("fabric_softener", "droplet", "I", 0, "assouplissant", "fabric softener")
add("stain_remover", "droplet", "I", 0, "detachant", "détachant", "stain remover")
add("lint_roller", "roll", "I", 0, "rouleau anti peluche", "rouleau anti-peluche")
add("iron_steam", "iron", "I", 0, "fer vapeur", "steam iron")
add("steamer_clothes", "wind", "I", 0, "defroisseur", "défroisseur", "garment steamer")
add("sewing_kit", "needle", "I", 0, "trousse a couture", "trousse à couture", "sewing kit")
add("clothes_pins", "paperclip", "I", 0, "pinces a linge", "pinces à linge")
add("drying_rack", "rows-3", "I", 0, "etendoir", "étendoir", "drying rack")
add("hamper", "box", "C", 1, "panier a linge", "panier à linge", "hamper")
add("recycle_bin", "recycle", "C", 1, "bac de recyclage", "recycle bin")
add("vacuum_bags", "package", "I", 0, "sacs d aspirateur", "sacs d'aspirateur")
add("vacuum_filter", "filter", "I", 0, "filtre d aspirateur", "filtre d'aspirateur")

# ——— Outillage / bricolage ———
add("circular_saw", "disc", "I", 1, "scie circulaire", "circular saw")
add("jigsaw_tool", "puzzle", "I", 1, "scie sauteuse", "scie sauteuse", "jigsaw")
add("miter_saw", "disc", "I", 0, "scie a onglet", "scie à onglet")
add("angle_grinder", "disc", "I", 1, "meuleuse", "angle grinder")
add("orbital_sander", "circle", "I", 1, "ponceuse orbitale", "sander")
add("belt_sander", "rectangle-horizontal", "I", 0, "ponceuse a bande", "ponceuse à bande")
add("heat_gun", "flame", "I", 0, "pistolet a chaleur", "pistolet à chaleur", "heat gun")
add("nail_gun", "hammer", "I", 0, "cloueur", "nail gun")
add("staple_gun", "paperclip", "I", 0, "agrafeuse de construction", "staple gun")
add("impact_driver", "drill", "I", 1, "visseuse a choc", "visseuse à choc", "impact driver")
add("rotary_tool", "cog", "I", 0, "outil multifonction", "dremel", "rotary tool")
add("multimeter", "gauge", "I", 1, "multimetre", "multimètre", "multimeter")
add("wire_stripper", "scissors", "I", 0, "pince a denuder", "pince à dénuder")
add("voltage_tester", "zap", "I", 0, "testeur de tension", "voltage tester")
add("pipe_wrench", "wrench", "I", 0, "cle a pipe", "clé à pipe", "pipe wrench")
add("adjustable_wrench", "wrench", "I", 1, "cle anglaise", "clé anglaise", "adjustable wrench")
add("socket_set", "cog", "I", 1, "jeu de douilles", "socket set")
add("allen_keys", "hexagon", "I", 0, "cles allen", "clés allen", "hex keys")
add("torque_wrench", "wrench", "I", 0, "cle dynamometrique", "clé dynamométrique")
add("crowbar", "minus", "I", 0, "pied de biche", "crowbar")
add("clamp_tool", "flip-vertical", "I", 0, "serre joint", "serre-joint", "clamp")
add("vise", "square", "I", 0, "etau", "étau", "vise")
add("chisel", "minus", "I", 0, "ciseau a bois", "ciseau à bois", "chisel")
add("hand_saw", "axe", "I", 1, "scie a main", "scie à main", "hand saw")
add("hacksaw", "axe", "I", 0, "scie a metaux", "scie à métaux", "hacksaw")
add("file_tool", "minus", "I", 0, "lime", "file tool")
add("rasp", "minus", "I", 0, "rape a bois", "râpe à bois")
add("plane_tool", "square", "I", 0, "rabot", "plane")
add("square_tool", "triangle", "I", 0, "equerre", "équerre", "carpenter square")
add("chalk_line", "minus", "I", 0, "cordeau", "chalk line")
add("stud_finder", "scan", "I", 0, "detecteur de montants", "détecteur de montants")
add("laser_level", "laser", "I", 0, "niveau laser", "laser level")
add("caulk_gun", "syringe", "I", 0, "pistolet a calfeutrer", "pistolet à calfeutrer")
add("paint_roller", "paint-bucket", "I", 1, "rouleau a peinture", "rouleau à peinture", "paint roller")
add("paint_brush", "paintbrush", "I", 1, "pinceau", "paint brush")
add("paint_tray", "square", "I", 0, "bac a peinture", "bac à peinture")
add("drop_cloth", "layers", "I", 0, "toile de protection", "drop cloth")
add("masking_tape", "roll", "I", 0, "ruban cache", "ruban-cache", "masking tape")
add("duct_tape", "roll", "I", 0, "ruban adhesif toilé", "ruban adhésif toilé", "duct tape")
add("electrical_tape", "roll", "I", 0, "ruban electrique", "ruban électrique")
add("glue_gun", "flame", "I", 0, "pistolet a colle", "pistolet à colle", "glue gun")
add("wood_glue", "droplet", "I", 0, "colle a bois", "colle à bois")
add("super_glue", "droplet", "I", 0, "super glue", "cyanoacrylate")
add("sandpaper", "square-dashed", "I", 0, "papier sablé", "papier sable", "sandpaper")
add("safety_glasses", "glasses", "I", 0, "lunettes de securite", "lunettes de sécurité")
add("work_gloves", "hand", "I", 0, "gants de travail", "work gloves")
add("ear_protection", "ear", "I", 0, "protecteurs auditifs", "ear muffs")
add("dust_mask", "shield", "I", 0, "masque anti poussiere", "masque anti-poussière")
add("hard_hat", "hard-hat", "I", 0, "casque de chantier", "hard hat")
add("knee_pads", "shield", "I", 0, "genouilleres", "genouillères")
add("extension_ladder", "ladder", "I", 1, "echelle", "échelle", "extension ladder")
add("step_stool", "stairs", "I", 1, "marchepied", "step stool")
add("scaffolding", "building", "I", 0, "echafaudage", "échafaudage")
add("wheelbarrow", "container", "I", 0, "brouette", "wheelbarrow")
add("garden_hose", "droplets", "I", 1, "boyau d arrosage", "boyau d'arrosage", "hose")
add("sprinkler", "droplets", "I", 0, "gicleur", "sprinkler")
add("lawn_mower", "fan", "I", 1, "tondeuse", "lawn mower")
add("string_trimmer", "wind", "I", 0, "coupe bordure", "coupe-bordure", "weed eater")
add("leaf_blower", "wind", "I", 0, "souffleur", "leaf blower")
add("hedge_trimmer", "scissors", "I", 0, "taille haie", "taille-haie")
add("pruning_shears", "scissors", "I", 0, "secateur", "sécateur", "pruners")
add("rake", "git-fork", "I", 0, "rateau", "râteau", "rake")
add("hoe", "minus", "I", 0, "houe", "binette", "hoe")
add("garden_fork", "git-fork", "I", 0, "fourche de jardin", "garden fork")
add("wheel_edger", "circle", "I", 0, "coupe gazon bordure")
add("seed_packet", "sprout", "I", 0, "sachet de graines", "seeds")
add("fertilizer", "sprout", "I", 0, "engrais", "fertilizer")
add("mulch", "leaf", "I", 0, "paillis", "mulch")
add("planter_box", "box", "C", 0, "jardiniere", "jardinière", "planter")
add("raised_bed", "square", "I", 0, "carre potager", "carré potager")
add("greenhouse_kit", "flower-2", "I", 0, "mini serre", "greenhouse kit")
add("compost_tumbler", "recycle", "I", 0, "composteur rotatif")

# ——— Électronique / bureau ———
add("e_reader", "book-open", "I", 1, "liseuse", "kindle", "e reader", "e-reader")
add("smartwatch", "watch", "I", 1, "montre connectee", "montre connectée", "smartwatch")
add("fitness_tracker", "activity", "I", 0, "bracelet connecte", "bracelet connecté", "fitness tracker")
add("action_camera", "camera", "I", 1, "camera d action", "caméra d'action", "gopro")
add("drone", "plane", "I", 1, "drone")
add("vr_headset", "glasses", "I", 0, "casque vr", "casque VR", "meta quest")
add("graphics_tablet", "pen-tool", "I", 0, "tablette graphique", "wacom")
add("drawing_tablet", "pen-tool", "I", 0, "tablette a dessin", "tablette à dessin")
add("label_printer", "printer", "I", 0, "imprimante a etiquettes", "imprimante à étiquettes")
add("laminator", "layers", "I", 0, "plastifieuse", "plastifieuse", "laminator")
add("shredder", "scissors", "I", 0, "dechiqueteuse", "déchiqueteuse", "shredder")
add("paper_cutter", "scissors", "I", 0, "massicot", "paper cutter")
add("binder", "book", "C", 0, "cartable a anneaux", "cartable à anneaux", "binder")
add("clipboard", "clipboard", "I", 0, "planchette a pince", "planchette à pince", "clipboard")
add("sticky_notes", "sticky-note", "I", 0, "papillons adhesifs", "papillons adhésifs", "post it", "post-it")
add("highlighter", "highlighter", "I", 0, "surligneur", "highlighter")
add("marker_permanent", "pen", "I", 0, "marqueur permanent", "sharpie")
add("whiteboard", "square", "I", 0, "tableau blanc", "whiteboard")
add("corkboard", "layout-grid", "I", 0, "tableau de liege", "tableau de liège", "corkboard")
add("push_pins", "map-pin", "I", 0, "punaise", "push pins")
add("rubber_band", "circle", "I", 0, "elastique", "élastique", "rubber band")
add("paper_clips", "paperclip", "I", 0, "trombones", "paper clips")
add("binder_clips", "paperclip", "I", 0, "pinces a reliure", "pinces à reliure")
add("calculator", "calculator", "I", 1, "calculatrice", "calculator")
add("label_maker", "tag", "I", 0, "etiqueteuse", "étiqueteuse", "label maker")
add("hole_punch", "circle", "I", 0, "perforatrice", "hole punch")
add("tape_dispenser", "roll", "I", 0, "derouleur de ruban", "dérouleur de ruban")
add("desk_organizer", "layout-grid", "C", 0, "organiseur de bureau", "desk organizer")
add("monitor_arm", "monitor", "I", 0, "bras pour moniteur", "monitor arm")
add("laptop_stand", "laptop", "I", 0, "support pour portable", "laptop stand")
add("usb_hub", "usb", "I", 1, "hub usb", "concentrateur usb")
add("docking_station", "monitor", "I", 1, "station d accueil portable", "docking station")
add("webcam_cover", "webcam", "I", 0, "cache webcam")
add("privacy_screen", "shield", "I", 0, "filtre de confidentialite", "filtre de confidentialité")
add("surge_protector", "zap", "I", 1, "parasurtenseur", "surge protector")
add("ups_battery", "battery-charging", "I", 0, "onduleur", "ups")
add("nas_drive", "server", "I", 1, "nas", "serveur nas")
add("network_switch", "network", "I", 0, "commutateur reseau", "commutateur réseau", "switch reseau")
add("ethernet_cable", "cable", "I", 0, "cable ethernet", "câble ethernet")
add("hdmi_cable", "cable", "I", 0, "cable hdmi", "câble HDMI")
add("displayport_cable", "cable", "I", 0, "cable displayport")
add("thunderbolt_cable", "cable", "I", 0, "cable thunderbolt")
add("usb_c_hub", "usb", "I", 0, "hub usb c", "hub USB-C")
add("sd_card_reader", "memory-stick", "I", 0, "lecteur de cartes sd")
add("external_hdd", "hard-drive", "I", 1, "disque dur externe", "external hdd")
add("flash_drive", "usb", "I", 1, "cle usb", "clé USB", "flash drive")
add("bluetooth_speaker", "speaker", "I", 1, "enceinte bluetooth")
add("soundbar", "audio-lines", "I", 1, "barre de son", "soundbar")
add("turntable", "disc", "I", 0, "tourne disque", "tourne-disque", "platine vinyle")
add("vinyl_record", "disc", "I", 0, "disque vinyle", "vinyl")
add("cd_player", "disc", "I", 0, "lecteur cd", "lecteur CD")
add("radio_clock", "radio", "I", 0, "radio reveil", "radio-réveil")
add("walkie_talkie", "radio", "I", 0, "talkie walkie", "walkie talkie")
add("gps_device", "map-pin", "I", 0, "gps portable", "GPS")
add("dash_cam", "car", "I", 0, "camera de tableau de bord", "caméra de tableau de bord", "dashcam")
add("car_charger", "battery-charging", "I", 0, "chargeur allume cigare", "chargeur allume-cigare")
add("obd_scanner", "cpu", "I", 0, "lecteur obd", "obd scanner")

# ——— Sport / loisirs / transport ———
add("treadmill", "footprints", "I", 1, "tapis de course", "treadmill")
add("exercise_bike", "bike", "I", 1, "velo stationnaire", "vélo stationnaire", "exercise bike")
add("elliptical", "activity", "I", 0, "elliptique", "elliptical")
add("weight_bench", "dumbbell", "I", 0, "banc de musculation", "weight bench")
add("dumbbells", "dumbbell", "I", 1, "halteres", "haltères", "dumbbells")
add("kettlebell", "dumbbell", "I", 0, "kettlebell")
add("resistance_bands", "link", "I", 0, "bandes elastiques", "bandes élastiques")
add("yoga_mat", "square", "I", 1, "tapis de yoga", "yoga mat")
add("foam_roller", "cylinder", "I", 0, "rouleau de mousse", "foam roller")
add("jump_rope", "circle", "I", 0, "corde a sauter", "corde à sauter")
add("pull_up_bar", "minus", "I", 0, "barre de traction", "pull up bar")
add("punching_bag", "circle", "I", 0, "sac de frappe", "punching bag")
add("tennis_racket", "circle", "I", 0, "raquette de tennis")
add("badminton_racket", "circle", "I", 0, "raquette de badminton")
add("golf_bag", "briefcase", "C", 0, "sac de golf", "golf bag")
add("soccer_ball", "circle", "I", 0, "ballon de soccer", "soccer ball")
add("basketball", "circle", "I", 0, "ballon de basketball")
add("football_ball", "circle", "I", 0, "ballon de football americain")
add("volleyball_ball", "circle", "I", 0, "ballon de volleyball")
add("frisbee", "circle", "I", 0, "frisbee")
add("skateboard", "boards", "I", 1, "planche a roulettes", "planche à roulettes", "skateboard")
add("rollerblades", "footprints", "I", 0, "patins a roues alignees", "patins à roues alignées")
add("scooter", "bike", "I", 0, "trottinette", "scooter")
add("electric_scooter", "zap", "I", 1, "trottinette electrique", "trottinette électrique")
add("hoverboard", "zap", "I", 0, "hoverboard")
add("life_jacket", "life-buoy", "I", 0, "veste de sauvetage", "life jacket")
add("snorkel", "waves", "I", 0, "tuba", "snorkel")
add("swim_goggles", "glasses", "I", 0, "lunettes de natation")
add("surfboard", "waves", "I", 0, "planche de surf")
add("paddleboard", "waves", "I", 0, "planche a pagaie", "planche à pagaie", "paddleboard")
add("life_raft", "life-buoy", "I", 0, "radeau de sauvetage")
add("fishing_rod", "fish", "I", 1, "canne a peche", "canne à pêche", "fishing rod")
add("tackle_box", "box", "C", 0, "boite a peche", "boîte à pêche", "tackle box")
add("camping_stove", "flame", "I", 1, "rechaud de camping", "réchaud de camping")
add("camping_chair", "armchair", "I", 0, "chaise de camping")
add("camping_table", "table", "I", 0, "table de camping")
add("sleeping_pad", "square", "I", 0, "matelas de sol", "sleeping pad")
add("tarpaulin", "square", "I", 0, "bache", "bâche", "tarp")
add("rope", "link", "I", 0, "corde", "rope")
add("carabiner", "link", "I", 0, "mousqueton", "carabiner")
add("backpacking_stove", "flame", "I", 0, "rechaud ultraléger", "réchaud ultraléger")
add("water_filter_outdoors", "droplets", "I", 0, "filtre a eau outdoor", "filtre à eau outdoor")
add("bear_canister", "cylinder", "C", 0, "bidon anti ours", "bidon anti-ours")
add("trail_map", "map", "I", 0, "carte de sentier", "trail map")
add("gps_watch", "watch", "I", 0, "montre gps", "montre GPS")
add("ski_boots", "footprints", "I", 0, "bottes de ski", "ski boots")
add("ski_poles", "minus", "I", 0, "batons de ski", "bâtons de ski")
add("snowshoes", "footprints", "I", 0, "raquettes a neige", "raquettes à neige")
add("toboggan", "square", "I", 0, "toboggan", "luge")
add("ice_skates", "footprints", "I", 0, "patins de hockey", "ice skates")
add("hockey_stick", "minus", "I", 0, "baton de hockey", "bâton de hockey")
add("helmet_bike", "hard-hat", "I", 0, "casque de velo", "casque de vélo")
add("bike_lock", "lock", "I", 0, "antivol de velo", "antivol de vélo")
add("bike_pump", "gauge", "I", 0, "pompe a velo", "pompe à vélo")
add("bike_light", "flashlight", "I", 0, "lumiere de velo", "lumière de vélo")
add("car_seat", "car", "I", 1, "siege d auto", "siège d'auto", "car seat")
add("booster_seat", "car", "I", 0, "rehausseur", "booster seat")
add("roof_rack", "car", "I", 0, "galerie de toit", "roof rack")
add("bike_rack", "bike", "I", 0, "porte velo", "porte-vélo")
add("trailer_hitch", "car", "I", 0, "attache remorque", "hitch")
add("jumper_cables", "zap", "I", 0, "cables de demarrage", "câbles de démarrage")
add("car_jack", "car", "I", 0, "cric", "car jack")
add("spare_tire", "circle-dot", "I", 0, "roue de secours", "spare tire")
add("tire_inflator", "gauge", "I", 0, "gonfleur", "tire inflator")
add("car_vacuum", "wind", "I", 0, "aspirateur de voiture")
add("roof_box", "box", "C", 0, "coffre de toit", "roof box")

# ——— Vêtements / accessoires ———
add("winter_coat", "shirt", "I", 1, "manteau d hiver", "manteau d'hiver", "parka")
add("rain_jacket", "cloud-rain", "I", 0, "impermeable", "imperméable", "rain jacket")
add("hoodie_sweat", "shirt", "I", 0, "ouate", "hoodie", "chandail a capuchon", "chandail à capuchon")
add("sweater_wool", "shirt", "I", 0, "chandail de laine", "sweater")
add("cardigan", "shirt", "I", 0, "cardigan")
add("blouse", "shirt", "I", 0, "blouse", "chemisier")
add("dress", "shirt", "I", 0, "robe", "dress")
add("skirt", "shirt", "I", 0, "jupe", "skirt")
add("shorts", "shirt", "I", 0, "short", "shorts")
add("jeans_pants", "shirt", "I", 0, "jeans", "pantalon jeans")
add("leggings", "shirt", "I", 0, "leggings")
add("socks", "footprints", "I", 0, "chaussettes", "socks")
add("underwear", "shirt", "I", 0, "sous vetements", "sous-vêtements", "underwear")
add("pajamas", "moon", "I", 0, "pyjama", "pajamas")
add("bathrobe", "shirt", "I", 0, "peignoir", "bathrobe")
add("scarf", "shirt", "I", 0, "foulard", "scarf", "cache nez", "cache-nez")
add("gloves_winter", "hand", "I", 0, "mitaines", "gants d hiver", "gants d'hiver")
add("beanie", "hard-hat", "I", 0, "tuque", "beanie", "bonnet")
add("cap_hat", "hard-hat", "I", 0, "casquette", "cap")
add("sun_hat", "sun", "I", 0, "chapeau de soleil", "sun hat")
add("tie", "minus", "I", 0, "cravate", "tie")
add("belt", "minus", "I", 0, "ceinture", "belt")
add("suspenders", "link", "I", 0, "bretelles", "suspenders")
add("boots_winter", "footprints", "I", 1, "bottes d hiver", "bottes d'hiver")
add("rain_boots", "droplets", "I", 0, "bottes de pluie", "rain boots")
add("sandals_shoes", "footprints", "I", 0, "sandales", "sandals")
add("slippers", "footprints", "I", 0, "pantoufles", "slippers")
add("dress_shoes", "footprints", "I", 0, "souliers habilles", "souliers habillés")
add("running_shoes", "footprints", "I", 0, "souliers de course", "running shoes")
add("hiking_boots", "footprints", "I", 1, "bottes de randonnee", "bottes de randonnée")
add("backpack_day", "backpack", "C", 0, "sac a dos quotidien", "sac à dos quotidien")
add("duffel_bag", "briefcase", "C", 1, "sac de sport", "duffel", "sac fourre tout", "sac fourre-tout")
add("tote_bag", "shopping-bag", "C", 0, "sac cabas", "tote")
add("messenger_bag", "briefcase", "C", 0, "sac messager", "messenger bag")
add("fanny_pack", "package", "C", 0, "sac banane", "fanny pack")
add("wallet_leather", "wallet", "I", 0, "portefeuille en cuir")
add("purse", "shopping-bag", "C", 0, "sac a main", "sac à main", "purse")
add("sunglasses", "sun", "I", 1, "lunettes de soleil", "sunglasses")
add("reading_glasses", "glasses", "I", 0, "lunettes de lecture")
add("jewelry_ring", "gem", "I", 0, "bague", "ring")
add("jewelry_necklace", "gem", "I", 0, "collier", "necklace")
add("jewelry_bracelet", "gem", "I", 0, "bracelet")
add("jewelry_earrings", "gem", "I", 0, "boucles d oreilles", "boucles d'oreilles")
add("watch_analog", "watch", "I", 0, "montre analogique")
add("cufflinks", "gem", "I", 0, "boutons de manchette", "cufflinks")

# ——— Médias / jouets / divers ———
add("board_game", "dice-5", "I", 1, "jeu de societe", "jeu de société", "board game")
add("card_game", "layout-grid", "I", 0, "jeu de cartes", "card game")
add("puzzle_game", "puzzle", "I", 0, "casse tete", "casse-tête", "puzzle")
add("lego_set", "toy-brick", "I", 1, "lego", "briques", "building blocks")
add("doll", "baby", "I", 0, "poupee", "poupée", "doll")
add("action_figure", "toy-brick", "I", 0, "figurine", "action figure")
add("stuffed_animal", "rabbit", "I", 0, "toutou", "peluche", "stuffed animal")
add("toy_car", "car", "I", 0, "voiture jouet", "toy car")
add("rc_car", "car", "I", 0, "voiture telecommandee", "voiture télécommandée")
add("drone_toy", "plane", "I", 0, "drone jouet")
add("kite", "wind", "I", 0, "cerf volant", "cerf-volant", "kite")
add("bubbles", "circle", "I", 0, "bulles de savon", "bubbles")
add("coloring_book", "book", "I", 0, "livre a colorier", "livre à colorier")
add("crayons", "pen", "I", 0, "crayons de cire", "crayons")
add("paint_set", "palette", "I", 0, "ensemble de peinture", "paint set")
add("sketchbook", "book", "I", 0, "carnet de croquis", "sketchbook")
add("instrument_ukulele", "music", "I", 0, "ukulele", "ukulélé")
add("instrument_violin", "music", "I", 0, "violon", "violin")
add("instrument_flute", "music", "I", 0, "flute", "flûte", "flute")
add("instrument_drums", "music", "I", 0, "batterie", "drums")
add("metronome", "timer", "I", 0, "metronome", "métronome")
add("music_stand", "music", "I", 0, "pupitre", "music stand")
add("sheet_music", "music", "I", 0, "partition", "sheet music")
add("ticket_stub", "ticket", "I", 0, "billet", "ticket")
add("passport", "book", "I", 0, "passeport", "passport")
add("id_card", "id-card", "I", 0, "carte d identite", "carte d'identité", "id card")
add("gift_card", "credit-card", "I", 0, "carte cadeau", "gift card")
add("coupon", "ticket", "I", 0, "coupon", "rabais")
add("stamp_collection", "stamp", "I", 0, "timbres", "stamp collection")
add("coin_collection", "circle-dollar-sign", "I", 0, "collection de pieces", "collection de pièces")
add("trophy", "trophy", "I", 0, "trophee", "trophée", "trophy")
add("medal", "medal", "I", 0, "medaille", "médaille", "medal")
add("flag", "flag", "I", 0, "drapeau", "flag")
add("banner", "flag", "I", 0, "banderole", "banner")
add("balloon", "party-popper", "I", 0, "ballon de fete", "ballon de fête")
add("wrapping_paper", "gift", "I", 0, "papier cadeau", "wrapping paper")
add("ribbon", "ribbon", "I", 0, "ruban", "ribbon")
add("greeting_card", "mail", "I", 0, "carte de souhaits", "greeting card")

print(f"NEW concepts defined: {len(NEW)}")


def fetch(stem: str) -> bytes | None:
    try:
        with urllib.request.urlopen(LUCIDE_CDN.format(stem), timeout=25) as r:
            data = r.read()
            return data if len(data) > 40 else None
    except Exception:
        return None


def material_fallback(typ: str) -> str:
    return {
        "L": "Icons.apartment_outlined",
        "C": "Icons.inventory_2_outlined",
        "I": "Icons.category_outlined",
    }[typ]


def main() -> None:
    LUCIDE.mkdir(parents=True, exist_ok=True)
    # ensure lucide license present
    if not (LUCIDE / "LICENSE").exists():
        lic = urllib.request.urlopen(
            "https://raw.githubusercontent.com/lucide-icons/lucide/main/LICENSE",
            timeout=30,
        ).read()
        (LUCIDE / "LICENSE").write_bytes(lic)

    existing_cat = CATALOG.read_text(encoding="utf-8")
    existing_keys = set(re.findall(r"'([a-z0-9_]+)':\s*Icons\.", existing_cat))

    ok = fail = skip = 0
    added_rows: list[tuple] = []
    stem_to_file: dict[str, str] = {}
    key_to_file: dict[str, str] = {}

    for row in NEW:
        key, stem, typ, boost, *terms = row
        if key in existing_keys:
            skip += 1
            continue
        # unique file per key for distinct graphics count
        fname = f"c6_{key}.svg"
        dest = LUCIDE / fname
        if not dest.exists():
            data = fetch(stem)
            if data is None:
                print("FAIL", key, stem)
                fail += 1
                continue
            dest.write_bytes(data)
        key_to_file[key] = fname
        stem_to_file[stem] = fname
        added_rows.append(row)
        ok += 1
        if ok % 50 == 0:
            print(f"... {ok} downloaded/added")

    print(f"added={ok} fail={fail} skipped_existing={skip}")

    # Patch catalog: insert before closing of _icons map
    insert_lines = []
    for row in added_rows:
        key, stem, typ, boost, *terms = row
        insert_lines.append(f"    '{key}': {material_fallback(typ)},")
    marker = "    'wallet_card': Icons.credit_card_outlined,\n  };"
    if marker not in existing_cat:
        # find last entry before };
        idx = existing_cat.rfind("\n  };\n}")
        if idx < 0:
            raise SystemExit("catalog marker not found")
        existing_cat = existing_cat[:idx] + "\n" + "\n".join(insert_lines) + existing_cat[idx:]
    else:
        existing_cat = existing_cat.replace(
            marker,
            "    'wallet_card': Icons.credit_card_outlined,\n"
            + "\n".join(insert_lines)
            + "\n  };",
        )
    CATALOG.write_text(existing_cat, encoding="utf-8")

    # Merge overrides: keep existing, add new lucide c6_*
    ov = OVERRIDES.read_text(encoding="utf-8")
    # append before closing };
    new_ov = []
    for key, fname in sorted(key_to_file.items()):
        if f"'{key}':" in ov:
            continue
        new_ov.append(f"    '{key}': _lu('{fname}'),")
    ov = ov.replace("\n  };\n}\n", "\n" + "\n".join(new_ov) + "\n  };\n}\n")
    OVERRIDES.write_text(ov, encoding="utf-8")

    # Append to gen_icon_dictionary RAW before closing ]
    gen = DICT_GEN.read_text(encoding="utf-8")
    dict_lines = ["    # ——— V4-09-c6 expansion ———"]
    for row in added_rows:
        key, stem, typ, boost, *terms = row
        terms_lit = ", ".join(json.dumps(t, ensure_ascii=False) for t in terms)
        dict_lines.append(f'    ("{key}", "{typ}", {boost}, {terms_lit}),')
    if "V4-09-c6 expansion" not in gen:
        gen = gen.replace(
            "\n]\n\nOUT =",
            "\n" + "\n".join(dict_lines) + "\n]\n\nOUT =",
        )
        DICT_GEN.write_text(gen, encoding="utf-8")

    # Lexical remaps for existing generics → specific when available
    remaps = [
        # (old_icon_hint_in_comment, pattern to find in RAW lines starting with old key)
    ]
    # Fix construction leftovers already done in c5.
    # Remap multiprise already done.
    # Move 'scie' stays construction; add circular_saw for scie circulaire via new terms.

    manifest = {
        "added_keys": len(added_rows),
        "failed": fail,
        "skipped_existing": skip,
        "keys": sorted(key_to_file.keys()),
    }
    (ROOT / "tool" / "_c6_expansion_manifest.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    print("manifest written", len(added_rows))


if __name__ == "__main__":
    main()
