import '../core/domain/action_models.dart';
import '../core/domain/analysis/analysis_records.dart';
import '../core/domain/inventory_models.dart';
import '../core/domain/inventory_name.dart';
import '../core/domain/purchase_models.dart';
import '../core/domain/reminder_models.dart';
import '../core/domain/stock_quantity.dart';
import '../core/profiles/inventory_profile.dart';

abstract final class AppStrings {
  static const appTitle = 'Inventory';
  static const inventory = 'Inventaire';
  static const spaceGoods = 'Biens';
  static const spaceStock = 'Stock';
  static const spaceToBuy = 'À acheter';
  static const spaceAnalysis = 'Analyse';
  static const spaceActions = 'Actions';
  static const actionsNeedGoods =
      'Associez un bien existant ou créez-en un nouveau (+).';
  static const addAction = 'Ajouter une action';
  static const createAction = 'Créer une action';
  static const actionTitleLabel = 'Intention';
  static const actionNotesLabel = 'Précisions';
  static const actionNotesHint =
      'Piste, condition, raison d’attendre, préparation…';
  static const actionNotesPointHint = 'Précision…';
  static const actionNotesAddPoint = 'Ajouter une précision';
  static const actionNotesRemovePoint = 'Retirer cette précision';
  static const actionOriginManual = 'Manuel';
  static const actionOriginObjective = 'Objectif';
  static const actionTargetLabel = 'Élément associé';
  static const actionNewGoodsLabel = 'Nouveau bien';
  static const actionNewGoodsHint = 'Nom du bien';
  static const actionBackToGoodsSelect = 'Revenir à la sélection';
  static const actionGoodsNameMatches =
      'Un bien portant ce nom existe déjà. Associez-le ou choisissez un nom distinct.';
  static const actionAssociateExisting = 'Associer';
  static const actionSisterTitleHint = 'Intention…';
  static const quickAddGoods = 'Créer un bien';

  static String actionOriginLabel(ActionOrigin origin) => switch (origin) {
    ActionOrigin.manual => actionOriginManual,
    ActionOrigin.objectiveSell => '$actionOriginObjective · $objectiveSell',
    ActionOrigin.objectiveDonate => '$actionOriginObjective · $objectiveDonate',
    ActionOrigin.objectiveRepair => '$actionOriginObjective · $objectiveRepair',
  };

  static const reminderCycleHint = 'Parcourir la fréquence';

  static String reminderFrequencyTrailingSemantics(
    int days, {
    required bool effective,
  }) {
    final state = effective ? reminderEnabled : reminderDisabled;
    return '$reminderConfigured · $days $reminderUnitDays · $state · $reminderCycleHint';
  }

  static const deleteActionTitle = 'Supprimer cette action ?';
  static const deleteActionBody =
      'L’intention sera supprimée. L’élément matériel est conservé.';
  static const actionSaveError = 'Impossible d’enregistrer cette action.';
  static const actionDeleteError = 'Impossible de retirer cette action.';
  static const actionUnavailable = 'Cette action n’est plus disponible.';
  static const nodeHasActionsError =
      'Retirez d’abord les actions associées à cet élément (ou à son contenu).';
  static const reminderAction = 'Rappel';
  static const reminderActivate = 'Activer le rappel';
  static const reminderConfigure = 'Configurer un rappel';
  static const reminderConfigured = 'Rappel';
  static const reminderFrequency = 'Fréquence';
  static const reminderUnitDays = 'jours';
  static const reminderUnitWeeks = 'semaines';
  static const reminderEnabled = 'Actif';
  static const reminderDisabled = 'Désactivé';
  static const reminderSnooze = 'Reporter une fois';
  static const reminderHideSnooze = 'Masquer le report';
  static const reminderApplySnooze = 'Appliquer le report';
  static const reminderSnoozeMinutesUnit = 'min';
  static const reminderSnoozeTooLate =
      'Ce report dépasserait la fin de la journée.';
  static const reminderDesiredTime = 'Heure souhaitée';
  static const reminderRemove = 'Retirer le rappel';
  static const reminderSaveError = 'Impossible d’enregistrer ce rappel.';
  static const bellTitle = 'Rappels';
  static const bellTooltip = 'Rappels à échéance';
  static const bellEmpty =
      'Aucun rappel ne demande actuellement votre attention.';
  static const bellSectionToday = 'Aujourd’hui';
  static const bellSectionPrevious = 'Rappels précédents';
  static const bellSeen = 'Vu';
  static const bellConsult = 'Consulter';

  static String reminderIntervalDaysLabel(int days) =>
      days == 1 ? '1 j' : '$days j';

  /// Sub-line remaining delay before next due (V4-RAP-01).
  /// Distinct from the configured interval (`N🔔` on the main line) and
  /// explicitly preserves the distinction with bell relevance.
  /// Used by Actions tree / fiche — not the transversal drawer (see
  /// [reminderDrawerOccurrenceLabel], V4-RAP-01-C6).
  static String reminderCountdownLabel({
    required bool enabled,
    required bool relevant,
    required bool snoozed,
    required DateTime? nextDue,
    required DateTime now,
  }) {
    if (!enabled) return '$reminderConfigured désactivé';
    if (nextDue == null) return '$reminderConfigured inactif';
    final remaining = nextDue.difference(now);
    final delay = _formatRemainingDelay(remaining);
    if (snoozed) return 'Reporté · $delay';
    if (relevant) return 'Pertinent · prochain $delay';
    return 'Prochain $delay';
  }

  /// Drawer sub-line: occurrence age + delay until next due (V4-RAP-01-C6).
  ///
  /// [ageDays] is the calendar age of the due occurrence shown in the drawer
  /// (0 = Aujourd’hui, 1 = Hier, 2 = Avant-hier, ≥3 = Échu). Age is
  /// informational only — not a membership filter (V4-RAP-04-C2).
  static String reminderDrawerOccurrenceLabel({
    required int ageDays,
    required bool enabled,
    required bool snoozed,
    required DateTime? nextDue,
    required DateTime now,
  }) {
    if (!enabled) return '$reminderConfigured désactivé';
    if (nextDue == null) return '$reminderConfigured inactif';
    final ageWord = switch (ageDays) {
      0 => 'Aujourd’hui',
      1 => 'Hier',
      2 => 'Avant-hier',
      _ => 'Échu',
    };
    final remaining = nextDue.difference(now);
    final delay = _formatRemainingDelay(remaining);
    if (snoozed) return '$ageWord · reporté · $delay';
    return '$ageWord · prochain $delay';
  }

  static String _formatRemainingDelay(Duration remaining) {
    if (remaining.isNegative || remaining.inMinutes < 1) {
      return 'imminent';
    }
    if (remaining.inHours < 1) {
      final mins = remaining.inMinutes;
      return 'dans $mins min';
    }
    if (remaining.inHours < 24) {
      final hours = remaining.inHours;
      final mins = remaining.inMinutes % 60;
      if (mins == 0) return 'dans $hours h';
      return 'dans ${hours}h${mins.toString().padLeft(2, '0')}';
    }
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    if (hours == 0) return 'dans $days j';
    return 'dans $days j $hours h';
  }

  static String reminderConsultationLabel({
    required int days,
    required bool enabled,
  }) {
    final display = reminderDaysToDisplay(days);
    final unit = switch (display.unit) {
      ReminderDurationUnit.days => reminderUnitDays,
      ReminderDurationUnit.weeks => reminderUnitWeeks,
    };
    final state = enabled ? reminderEnabled : reminderDisabled;
    return '$reminderConfigured · ${display.value} $unit · $state';
  }

  static const confirm = 'Confirmer';
  static const search = 'Recherche';
  static const history = 'Historique';
  static const settings = 'Paramètres';
  static const appearanceSection = 'Apparence';
  static const settingsGroupPreferences = 'Préférences';
  static const settingsGroupData = 'Données';
  static const settingsGroupAssistance = 'Assistance';
  static const backupSection = 'Sauvegarde et restauration';
  static const backupOperationInProgress =
      'Opération en cours. Attendez sa fin avant de quitter cette page.';
  static String pendingCorrespondencesCount(int count) =>
      count == 1 ? '1 élément à relier' : '$count éléments à relier';
  static const remindersSummaryAllAvailable = 'Tout est disponible';
  static String remindersSummary({
    required int essential,
    required int optional,
  }) {
    final parts = [
      if (essential > 0)
        essential == 1
            ? '1 point essentiel à vérifier'
            : '$essential points essentiels à vérifier',
      if (essential == 0) 'Essentiel disponible',
      if (optional > 0)
        optional == 1
            ? '1 option limitée ou désactivée'
            : '$optional options limitées ou désactivées',
    ];
    if (essential == 0 && optional == 0) return remindersSummaryAllAvailable;
    return parts.join(' · ');
  }

  static const remindersGroupEssential = 'Essentiel';
  static const remindersGroupPresentation = 'Présentation';
  static const remindersGroupContext = 'Contexte';

  // Profils (ENV-01) et environnement assisté (ENV-02 à 04).
  static const profileSection = 'Profil';
  static const profileDomestic = 'Domestique';
  static const profileBusiness = 'Entreprise';
  static String profileLabel(InventoryProfile profile) => switch (profile) {
    InventoryProfile.domestic => profileDomestic,
    InventoryProfile.business => profileBusiness,
  };
  static String profileDescription(InventoryProfile profile) =>
      switch (profile) {
        InventoryProfile.domestic => 'Logement, biens et provisions du foyer.',
        InventoryProfile.business =>
          'Locaux, équipements et fournitures de l’entreprise.',
      };
  static const profileHelp =
      'Inventory tient deux inventaires indépendants. Un seul est ouvert à '
      'la fois ; chacun a ses Biens, son Stock, ses achats, ses Actions, son '
      'apparence et ses sauvegardes. Les rappels des deux restent actifs et '
      's’affichent ensemble, chacun avec son profil.';
  static const profileStructureHelp =
      'À sa création, chaque inventaire reçoit une seule fois une arborescence '
      'de départ, réunie dans un emplacement propre à son usage : trois '
      'emplacements, cinq contenants et cinq éléments simples, distincts dans '
      'Biens et dans Stock (par exemple Maison ou appartement, Chambre '
      'principale, Bureau, Ordinateur). Inventory propose une position quand '
      'vous ajoutez un objet. Ces éléments proposés restent en italique tant '
      'que vous ne les avez pas utilisés ou modifiés. Tout est à vous : '
      'renommez, déplacez ou supprimez librement ; un élément supprimé ne '
      'revient pas.';
  static const profileActive = 'Ouvert';
  static const profileNotCreated = 'Créé à sa première ouverture.';
  static const profileOpen = 'Ouvrir';
  static String profileMarker(InventoryProfile profile) =>
      'Profil ${profileLabel(profile)}';
  static const profileFirstUseTitle = 'Quel inventaire commencer ?';
  static const profileFirstUseHelp =
      'Inventory tient deux inventaires indépendants. Choisissez celui par '
      'lequel commencer ; l’autre pourra être ouvert à tout moment depuis '
      'Paramètres.';
  static const profileFirstUseConfirm = 'Commencer';
  static String profileActivated(InventoryProfile profile) =>
      'Profil ${profileLabel(profile)} ouvert.';
  static const profileSwitchWorkInProgress =
      'Terminez ou fermez la saisie en cours avant de changer de profil.';
  static const profileSwitchBusy = 'Changement de profil déjà en cours.';
  static String profileMissing(InventoryProfile profile) =>
      'L’inventaire ${profileLabel(profile)} est introuvable sur cet '
      'appareil. Aucun inventaire n’a été recréé.';
  static const profileActivationFailed =
      'Impossible d’ouvrir ce profil. Le profil précédent reste ouvert.';
  static const profileStartFailed =
      'Impossible d’ouvrir l’inventaire. Aucune donnée n’a été modifiée.';
  static const profileRegistryUnreadable =
      'La liste des profils de cet appareil est illisible. Aucun inventaire '
      'n’a été modifié ni recréé. Choisissez l’inventaire à ouvrir.';
  static String profileOpenOther(InventoryProfile profile) =>
      'Ouvrir ${profileLabel(profile)}';
  static String backupProfileScope(InventoryProfile profile) =>
      'La restauration concerne l’inventaire ${profileLabel(profile)} '
      'seulement. Chaque profil existant se sauvegarde dans son propre fichier.';
  static String restoreTargetProfile(InventoryProfile profile) =>
      'Inventaire remplacé : ${profileLabel(profile)}.';
  static String restoreOtherUsage(String usages) =>
      'Cette sauvegarde a été faite pour un autre usage ($usages) : ses '
      'éléments et son orientation remplaceront ceux de ce profil.';
  static const contextPersonal = 'Maison ou appartement';
  static const contextProfessional = 'Travail autonome';
  static const contextBusiness = 'Entreprise';
  static const contextOrganization = 'Organisation';
  static const locationSuggestionsLabel = 'Suggestions';
  static const unconfirmedNode = '(proposé)';
  static const environmentStructureError =
      'Impossible de préparer les structures de base. Réessayez.';
  static String environmentStructureOutcome({
    required Map<InventorySpace, int> created,
    required int adopted,
    required List<String> ambiguous,
    int reorganized = 0,
  }) {
    final createdIn = [
      for (final space in const [
        InventorySpace.goods,
        InventorySpace.stock,
        InventorySpace.toBuy,
      ])
        if ((created[space] ?? 0) > 0)
          '${created[space]} dans ${spaceLabel(space)}',
    ];
    final total = created.values.fold(0, (sum, count) => sum + count);
    final parts = <String>[
      if (total > 0)
        '${total == 1 ? 'élément de base créé' : 'éléments de base créés'} : '
            '${createdIn.join(', ')}',
      if (adopted > 0)
        adopted == 1
            ? '1 emplacement existant reconnu'
            : '$adopted emplacements existants reconnus',
      if (reorganized > 0)
        reorganized == 1
            ? '1 élément de base réorganisé'
            : '$reorganized éléments de base réorganisés',
      if (ambiguous.isNotEmpty)
        'non créé, car ce nom désigne déjà plusieurs éléments ou un élément '
            'd’une autre nature : ${ambiguous.join(', ')}',
    ];
    if (parts.isEmpty) return 'Les éléments de base sont déjà en place.';
    final text = parts.join(' · ');
    return '${text[0].toUpperCase()}${text.substring(1)}.';
  }

  static String pendingCorrespondences(
    List<({InventorySpace space, String name})> pending,
  ) =>
      'À relier : ${[for (final entry in pending) '${InventoryName.display(entry.name)} dans ${spaceLabel(entry.space)}'].join(', ')}. Ce nom y désigne déjà plusieurs éléments, un élément '
      'd’une autre nature ou un autre bien ; renommez ou fusionnez-les pour '
      'qu’Inventory sache lequel utiliser.';
  static String spaceLabel(InventorySpace space) => switch (space) {
    InventorySpace.goods => spaceGoods,
    InventorySpace.stock => spaceStock,
    InventorySpace.toBuy => spaceToBuy,
    InventorySpace.analysis => spaceAnalysis,
  };
  static const remindersPresentationSection = 'Rappels et notifications';
  static const remindersPresentationHelp =
      'Inventory vous indique ici ce qui est disponible pour vous prévenir. '
      'Un réglage favorable n’assure pas que vous verrez ou entendrez chaque '
      'rappel : le téléphone et ses modes (silence, écran verrouillé, '
      'économies d’énergie) restent déterminants.';
  static const remindersPreviewTitle = 'Aperçu d’un rappel';
  static const remindersPreviewHelp =
      'Exemple représentatif : le titre de l’action et le bien associé. '
      'Android et le constructeur contrôlent l’apparence réelle.';
  static const remindersPreviewAction = 'Nettoyer le réfrigérateur';
  static const remindersPreviewGood = 'Réfrigérateur';
  static const remindersPreviewApp = 'Inventory';
  static const remindersPreviewConsult = 'Consulter';
  static const remindersPreviewSnooze = 'Reporter';
  static const remindersPreviewSeen = 'Vu';
  static const remindersPreviewHidden =
      'Les notifications sont désactivées : ce rappel ne s’afficherait pas '
      'hors de l’application. La cloche reste disponible dans Inventory.';
  static const remindersPreviewSilent =
      'Le rappel peut s’afficher, sans le son du canal.';
  static const remindersPreviewNoVibration =
      'Le rappel peut s’afficher, sans vibration.';
  static const remindersPreviewBannerLimited =
      'La bannière en haut de l’écran peut être absente ou plus discrète.';
  static const remindersPreviewExactLimited =
      'L’échéance peut partir avec un léger décalage.';
  static const remindersPreviewBackgroundLimited =
      'Les économies d’énergie peuvent retarder le déclenchement.';
  static const remindersPreviewDndLimited =
      'Ne pas déranger peut réduire ou bloquer le son et la vibration.';
  static const remindersPreviewLockscreenUnknown =
      'L’affichage sur l’écran verrouillé dépend d’un réglage du téléphone, '
      'que Inventory ne peut pas lire.';
  static const remindersPreviewOverlayOff =
      'Sans bannière persistante, la notification et la cloche restent le filet.';
  static const remindersGroupEssentialHelp =
      'Sans ces capacités, un rappel peut manquer ou arriver en retard.';
  static const remindersGroupPresentationHelp =
      'Ces préférences changent la façon dont le rappel se présente, pas son existence.';
  static const remindersGroupContextHelp =
      'Ces conditions du téléphone influencent le moment ou le signal, sans remplacer les capacités essentielles.';
  static const remindersStatusAvailable = 'Disponible';
  static const remindersStatusLimited = 'Limité';
  static const remindersStatusDisabled = 'Désactivé';
  static const remindersStatusUnknown = 'À vérifier';
  static const remindersStatusUnused = 'Non utilisée';
  static const remindersCapNotifications = 'Notifications';
  static const remindersCapNotificationsBenefit =
      'Sans elles, Inventory ne peut pas afficher de rappel hors de l’application. '
      'La cloche reste disponible dans Inventory.';
  static const remindersCapNotificationsOff =
      'Intervention : ouvrez les réglages et autorisez les notifications d’Inventory.';
  static const remindersCapExactOff =
      'Intervention : autorisez les horaires précis. Sinon Inventory programme de façon approximative.';
  static const remindersCapBackgroundOff =
      'Intervention : ouvrez les réglages de batterie si des échéances manquent. Inventory ne force aucune exemption.';
  static const remindersCapBannerOff =
      'Intervention : ouvrez les réglages du canal Rappels et rétablissez la bannière.';
  static const remindersCapSoundOff =
      'Intervention : ouvrez les réglages du canal Rappels et rétablissez le son.';
  static const remindersCapVibrationOff =
      'Intervention : ouvrez les réglages du canal Rappels et rétablissez la vibration.';
  static const remindersCapLockscreenOff =
      'Intervention : suivez le guide, puis essayez un rappel écran verrouillé.';
  static const remindersCapOverlayOff =
      'Intervention : autorisez la bannière persistante si vous voulez garder le rappel au-dessus des autres applications.';
  static const remindersCapDndOff =
      'Intervention : ouvrez Ne pas déranger si les rappels restent trop discrets.';
  static const remindersCapUsageOff =
      'Intervention facultative : autorisez les transitions d’écran pour affiner une restitution silencieuse.';
  static const remindersCapNativeBanner = 'Bannière de notification';
  static const remindersCapNativeBannerBenefit =
      'Permet l’apparition en haut de l’écran à l’échéance, selon le téléphone.';
  static const remindersCapSound = 'Son';
  static const remindersCapSoundBenefit =
      'Signale l’échéance même si l’écran est éteint, si le mode ne le bloque pas.';
  static const remindersCapVibration = 'Vibration';
  static const remindersCapVibrationBenefit =
      'Complète le signal à l’échéance lorsque le téléphone le permet.';
  static const remindersCapLockscreen = 'Écran verrouillé';
  static const remindersCapLockscreenBenefit =
      'Affiche le rappel sur l’écran de verrouillage. Ce réglage est souvent '
      'global au téléphone : Inventory ne peut pas le lire automatiquement.';
  static const remindersCapLockscreenAction = 'Voir le guide';
  static const remindersCapLockscreenGuide =
      'Dans les réglages Android, ouvrez Notifications (ou Écran de verrouillage) '
      'et autorisez l’affichage des notifications sur l’écran verrouillé. '
      'Puis utilisez « Essayer un rappel » pour vérifier.';
  static const remindersCapPersistentBanner = 'Bannière persistante';
  static const remindersCapPersistentBannerBenefit =
      'Garde une présentation visible au-dessus des autres applications tant '
      'qu’un rappel demande votre attention. Sans cette autorisation, les '
      'notifications et la cloche restent le filet.';
  static const remindersCapBackground = 'Fonctionnement en arrière-plan';
  static const remindersCapBackgroundBenefit =
      'Les économies d’énergie du téléphone peuvent retarder les rappels. '
      'Inventory ne force aucune exemption ; vous pouvez ajuster le réglage '
      'si des échéances manquent.';
  static const remindersCapDnd = 'Ne pas déranger';
  static const remindersCapDndBenefit =
      'Lorsqu’il est actif, le son et la vibration peuvent être réduits ou '
      'bloqués, même si les notifications sont autorisées.';
  static const remindersCapExact = 'Horaires précis';
  static const remindersCapExactBenefit =
      'Lorsque le téléphone l’autorise, Inventory programme les échéances et '
      'les reprises de report avec plus de précision. Sinon, il utilise '
      'automatiquement la programmation approximative.';
  static const remindersCapUsage = 'Transitions d’écran (optionnel)';
  static const remindersCapUsageBenefit =
      'Accès optionnel aux transitions d’écran / verrouillage déjà produites '
      'par Android, sans enregistrer quelles applications vous utilisez. '
      'Sert uniquement à mieux choisir le moment d’une restitution silencieuse '
      'lorsqu’un rappel demande déjà votre attention.';
  static const remindersOpenSettings = 'Ouvrir les réglages';
  static const remindersOpenChannel = 'Réglages du canal Rappels';
  static const remindersOverlayEnable = 'Autoriser la bannière persistante';
  static const remindersExactEnable = 'Autoriser les horaires précis';
  static const remindersUsageEnable = 'Autoriser les transitions d’écran';
  static const remindersTrialTitle = 'Essayer un rappel';
  static const remindersTrialHelp =
      'Envoie une présentation d’essai avec les mêmes mécanismes que vos '
      'rappels, sans créer de bien, d’action ni de rappel permanent.';
  static const remindersTrialStart = 'Essayer maintenant';
  static const remindersTrialDeferred = 'Essayer dans environ 1 minute';
  static const remindersTrialDeferredHelp =
      'Programmation réelle différée : verrouillez le téléphone ou quittez '
      'Inventory avant l’échéance pour observer la présentation.';
  static const remindersTrialStop = 'Retirer l’essai';
  static const remindersTrialStarted =
      'Essai envoyé. Vérifiez bannière, son, vibration ou écran verrouillé '
      'selon votre situation. Ce n’est pas une garantie pour chaque rappel futur.';
  static const remindersTrialDeferredStarted =
      'Essai différé programmé. Vous pouvez verrouiller le téléphone ou '
      'changer d’application ; la présentation partira à l’échéance.';
  static const remindersTrialStopped = 'Présentation d’essai retirée.';
  static const remindersDegradedNote =
      'Si une capacité est limitée ou désactivée, Inventory conserve ce qui '
      'reste disponible (notifications, cloche) sans perdre vos intentions.';
  static const chromaticHarmony = 'Harmonie chromatique';
  static const harmonyFamilyMusicales = 'Musicales';
  static const harmonyFamilyMatieres = 'Matières';
  static const harmonyFamilyNocturnes = 'Nocturnes';
  static const harmonyFamilyElegance = 'Élégance';
  static const harmonyMineral = 'Minéral';
  static const harmonyJazz = 'Jazz';
  static const harmonyFunk = 'Funk';
  static const harmonySwing = 'Swing';
  static const harmonyClassique = 'Classique';
  static const harmonyGraphite = 'Graphite';
  static const harmonyPigmentsNaturels = 'Pigments naturels';
  static const harmonyEncreEtPapier = 'Encre et papier';
  static const harmonyTitane = 'Titane';
  static const harmonyPorcelaine = 'Porcelaine';
  static const harmonyObsidienne = 'Obsidienne';
  static const harmonyNocturne = 'Nocturne';
  static const harmonyEclipse = 'Éclipse';
  static const harmonyMidnightJazz = 'Midnight Jazz';
  static const harmonyForetNocturne = 'Forêt nocturne';
  static const harmonyAmbre = 'Ambre';
  static const harmonyRosePoudre = 'Rose poudré';
  static const harmonyAmethyste = 'Améthyste';
  static const harmonyPivoine = 'Pivoine';
  static const harmonyLavande = 'Lavande';
  static const harmonyVelours = 'Velours';
  static const chromaticPresence = 'Présence chromatique';
  static const surfaceClarity = 'Clarté des surfaces';
  static String percentLabel(int percent) => '$percent %';
  static const expandBranch = 'Afficher le contenu';
  static const collapseBranch = 'Masquer le contenu';
  static const itemObjective = 'Objectif';
  static const objectiveNone = 'Aucun';
  static const objectiveSell = 'Vendre';
  static const objectiveDonate = 'Donner';
  static const objectiveRepair = 'Réparer';

  static String labelForObjective(ItemObjective objective) =>
      switch (objective) {
        ItemObjective.none => objectiveNone,
        ItemObjective.sell => objectiveSell,
        ItemObjective.donate => objectiveDonate,
        ItemObjective.repair => objectiveRepair,
      };

  static const mainPhoto = 'Photo principale';
  static const photoAndDocument = 'Photo et document';
  static const addPhotoGallery = 'Galerie';
  static const addPhotoCamera = 'Caméra';
  static const replacePhoto = 'Remplacer';
  static const removePhoto = 'Supprimer la photo';
  static const removePhotoConfirmTitle = 'Supprimer la photo ?';
  static const removePhotoConfirmBody =
      'La suppression sera appliquée à l’enregistrement de la fiche.';
  static const photoProcessing = 'Optimisation de la photo…';
  static const photoError = 'Impossible de traiter cette photo.';
  static const photoPermissionDenied = 'Permission refusée pour la photo.';

  static const supportingDocuments = 'Documents justificatifs';
  static const supportingDocumentsEmpty = 'Aucun document pour le moment.';
  static const addDocument = 'Ajouter un document';
  static const documentAction = 'Reçus';
  static const removeDocument = 'Retirer';
  static const removeDocumentConfirmTitle = 'Retirer ce document ?';
  static const removeDocumentConfirmBody =
      'Le retrait sera appliqué à l’enregistrement de la fiche.';
  static const documentProcessing = 'Ajout du document…';
  static const documentError = 'Impossible d’ajouter ce document.';
  static const documentTooLarge = 'Ce fichier dépasse la limite de 15 Mo.';
  static const documentUnsupportedType =
      'Format non pris en charge. Utilisez PDF, JPEG, PNG ou WebP.';
  static const documentOpenError =
      'Aucune application compatible n’est disponible pour ouvrir ce fichier.';
  static const documentMissing = 'Ce document n’est plus disponible.';

  static const iconPickerTitle = 'Icône';
  static const iconPickerSearch = 'Rechercher une icône';
  static const iconAutomaticGeneric = 'Automatique (générique)';
  static const iconAutomaticHelp =
      'Suit le nom tant qu’aucune icône n’est choisie manuellement.';
  static const chooseIcon = 'Choisir l’icône';
  static const iconManual = 'Icône manuelle';

  static String iconAutomaticNamed(String key) => 'Automatique ($key)';

  static String documentSizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} Ko';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }

  static const inventoryEmpty = 'Aucun emplacement pour le moment.';
  static const stockEmpty = 'Aucun produit en stock pour le moment.';
  static const toBuyEmpty = 'Aucun besoin à acheter pour le moment.';
  static const needType = 'Article à acheter';
  static const newNeedTitle = 'Nouvel article à acheter';
  static const desiredQuantity = 'Quantité souhaitée';
  static const remainingQuantity = 'Quantité restante';
  static const targetPrice = 'Prix cible';
  static const paidPrice = 'Prix payé';
  static const purchaseAction = 'Acheté';
  static const acquireToGoods = 'Acquérir vers Biens';
  static const acquireToStock = 'Acquérir vers Stock';
  static const purchaseTitle = 'Confirmer l’achat';
  static const purchaseSuccess = 'Achat enregistré.';
  static const purchaseError = 'Impossible d’enregistrer cet achat.';
  static const abandonNeed = 'Abandonner';
  static const abandonNeedConfirmTitle = 'Abandonner ce besoin ?';
  static const abandonNeedConfirmBody =
      'Il quittera la liste active. Aucun bien ni produit Stock ne sera créé.';
  static const abandonSuccess = 'Besoin abandonné.';
  static const purchaseHistoryEmpty = 'Aucun achat ni abandon pour le moment.';
  static const purchaseDestination = 'Destination';
  static const destinationGoods = 'Biens';
  static const destinationStock = 'Stock';
  static const stockLinkMode = 'Produit Stock';
  static const stockCreateNew = 'Créer un nouveau produit';
  static const stockKeepLevel = 'Associer — conserver le niveau';
  static const stockResetLevel = 'Associer — remettre à 1';
  static const chooseStockProduct = 'Choisir un produit existant';
  static const purchaseQuantity = 'Quantité acquise';
  static const goodsValuationOnPurchase = 'Valorisation du bien';
  static String labelForPurchaseEvent(PurchaseEventType type) => switch (type) {
    PurchaseEventType.acquire => 'Achat',
    PurchaseEventType.abandon => 'Abandon',
  };
  static const stockQuantity = 'Quantité de référence';
  static const stockReferenceInvalid =
      'Indiquez un entier ≥ 1, ou laissez vide.';
  static const stockRemainingLevel = 'Niveau restant';
  static const stockMovements = 'Historique';
  static const stockHistoryEmpty = 'Aucun changement pour le moment.';
  static const stockProductType = 'Produit';
  static const newStockProductTitle = 'Nouveau produit';
  static const stockLevelUpdated = 'Niveau mis à jour.';
  static String stockLevelChange(String from, String to) => '$from → $to';
  static String labelForStockMovement(StockMovementType type) => switch (type) {
    StockMovementType.initial => 'Création',
    StockMovementType.supply => 'Approvisionnement',
    StockMovementType.consume => 'Consommation',
    StockMovementType.correct => 'Changement de niveau',
  };

  static String emptyMessageForSpace(InventorySpace space) => switch (space) {
    InventorySpace.goods => inventoryEmpty,
    InventorySpace.stock => stockEmpty,
    InventorySpace.toBuy => toBuyEmpty,
    InventorySpace.analysis => inventoryEmpty,
  };

  static String labelForSpace(InventorySpace space) => switch (space) {
    InventorySpace.goods => spaceGoods,
    InventorySpace.stock => spaceStock,
    InventorySpace.toBuy => spaceToBuy,
    InventorySpace.analysis => spaceAnalysis,
  };
  static const inventoryLoading = 'Chargement de l’inventaire…';
  static const inventoryReadError = 'Impossible de charger l’inventaire.';
  static const branchLoading = 'Chargement du contenu…';
  static const branchReadError = 'Impossible de charger ce contenu.';
  static const retry = 'Réessayer';
  static const locationType = 'Emplacement';
  static const itemType = 'Bien simple';
  static const itemContainerType = 'Bien-contenant';

  /// Unified goods creation entry (UX-01); internal types unchanged.
  static const goodsItemType = 'Bien';
  static const goodsItemExample = 'Ex. : Livre, Câble, Armoire, Boîte';
  static const isContainerLabel = 'Contenant';
  static const rename = 'Renommer';
  static const convertToContainer = 'Transformer en bien-contenant';
  static const convertToContainerConfirm =
      'L’emplacement devient un bien-contenant. '
      'Ses contenus et son identifiant sont conservés.';
  static const convertToContainerSuccess = 'Transformé en bien-contenant.';
  static const convertToContainerError =
      'Impossible de transformer cet emplacement.';
  static const finishEntry = 'Terminer';
  static const add = 'Ajouter';
  static const addRootLocation = 'Ajouter un emplacement';
  static const chooseParent = 'Choisir un emplacement';
  static const chooseParentHelp =
      'Ouvrez une branche, puis choisissez un emplacement ou un bien-contenant.';
  static const createTitle = 'Ajouter';
  static const chooseTypeTitle = 'Choisir le type';
  static const newLocationTitle = 'Nouvel emplacement';
  static const newItemTitle = 'Nouveau bien';
  static const newItemContainerTitle = 'Nouveau bien';
  static const rootLocation = 'Emplacement principal';
  static const hierarchyPosition = 'Position';
  static const nextHierarchyPosition = 'Position suivante';
  static const previousHierarchyPosition = 'Position précédente';
  static const quickAddLocation = 'Créer un emplacement';
  static const createAndContinue = 'Enregistrer et ajouter un autre';
  static const setFinancialPrice = 'Renseigner un prix';
  static const nodeType = 'Type';
  static const nodeName = 'Nom';
  static const itemNameLabel = 'Nom du bien';
  static const nameRequired = 'Saisissez un nom.';
  static String nameTooLong(int max) =>
      'Le nom ne peut pas dépasser $max caractères.';
  static const itemKindLabel = 'Nature du bien';
  static const itemKindHelp =
      'Un bien-contenant garde sa propre valeur et peut recevoir d’autres biens.';
  static const cannotConvertWithChildren =
      'Retirez ou déplacez d’abord le contenu avant de passer en bien simple.';
  static const parentRequired = 'Choisissez une position.';
  static const amountInvalid = 'Saisissez un montant valide.';
  static const create = 'Créer';
  static const creating = 'Création…';
  static const cancel = 'Annuler';
  static const creationSuccess = 'Élément ajouté.';
  static const creationError = 'Impossible d’ajouter cet élément. Réessayez.';
  static const parentUnavailable =
      'Cet emplacement n’est plus disponible. '
      'Annulez et choisissez un autre emplacement.';
  static const discardTitle = 'Abandonner la création ?';
  static const discardMessage =
      'Les informations saisies ne seront pas enregistrées.';
  static const continueEditing = 'Continuer';
  static const discard = 'Abandonner';
  static const detailsTitle = 'Bien';
  static const detailsLoading = 'Chargement de la fiche…';
  static const detailsReadError = 'Impossible de charger cette fiche.';
  static const nodeUnavailable = 'Cet élément n’est plus disponible.';
  static const edit = 'Modifier';
  static const editTitle = 'Modifier le bien';
  static const financialValueLabel = 'Valeur financière';
  static const sentimentalValueLabel = 'Valeur sentimentale';
  static const financialModeCad = 'Financière (CAD)';
  static const filterAll = 'Tous';
  static const filterItems = 'Biens simples';
  static const filterItemContainers = 'Biens-contenants';
  static const filterLocations = 'Emplacements';
  static const moreFilters = 'Autres filtres';
  static const withdrawAction = 'Retirer…';
  static const nodeCondition = 'État';
  static const nodeQuantity = 'Quantité';
  static const decreaseQuantity = 'Diminuer la quantité';
  static const increaseQuantity = 'Augmenter la quantité';
  static String qtyShort(int quantity) => 'Qté : $quantity';
  static const nodeParent = 'Emplacement parent';
  static const nodePath = 'Chemin complet';
  static const valuationMode = 'Mode de valorisation';
  static const valuationNone = 'Aucune valorisation';
  static const financialMode = 'Financier';
  static const sentimentalMode = 'Sentimental';
  static const financialInput = 'Montant unitaire (CAD)';
  static const financialInvalid =
      'Saisissez un montant positif ou nul avec au plus deux décimales.';
  static const sentimentalInput = 'Note sentimentale';
  static const sentimentalRequired = 'Choisissez une note de 1 à 5.';
  static const financialUnitValue = 'Valeur financière par unité';
  static const financialTotalValue = 'Total financier';
  static const sentimentalValue = 'Valeur sentimentale';
  static const quantityInvalid =
      'Saisissez un nombre entier supérieur ou égal à 1.';
  static const financialTotalOverflow = 'Le total financier est trop élevé.';
  static const editDiscardTitle = 'Abandonner les modifications ?';
  static const editSuccess = 'Modifications enregistrées.';
  static const editError =
      'Impossible d’enregistrer les modifications. Réessayez.';
  static const move = 'Déplacer';
  static const destination = 'Destination';
  static const inventoryRoot = 'Racine de l’inventaire';
  static const parentLevel = 'Niveau précédent';
  static const moveSuccess = 'Élément déplacé.';
  static const moveError = 'Impossible de déplacer cet élément. Réessayez.';
  static const invalidDestination =
      'Cette destination n’est plus disponible ou ne peut pas recevoir cet élément. '
      'Choisissez une autre destination.';
  static const cyclicDestination =
      'Un élément ne peut pas être déplacé dans lui-même ou dans son contenu.';
  static const searchByName = 'Rechercher par nom';
  static const clearSearch = 'Effacer la recherche';
  static const searchInitial = 'Saisissez un nom ou choisissez un filtre.';
  static const searchLoading = 'Recherche en cours…';
  static const searchEmpty = 'Aucun élément actif ne correspond.';
  static const searchReadError = 'Impossible d’effectuer la recherche.';
  static const searchFilters = 'Filtres';
  static const searchFiltersHelp = 'Les critères sélectionnés se combinent.';
  static const searchNoFilters = 'Tous les types et emplacements';
  static const allNodeTypes = 'Tous les types';
  static const allBranches = 'Tous les emplacements';
  static const chooseSearchBranch = 'Choisir une branche';
  static const searchBranchHelp =
      'La recherche inclut tous les descendants de la branche choisie.';
  static const searchHere = 'Rechercher dans cette branche';
  static const noSearchBranches =
      'Aucun emplacement ou bien-contenant à ce niveau.';
  static const searchBranchReadError = 'Impossible de charger cette branche.';
  static const searchBranchUnavailable =
      'La branche sélectionnée n’est plus disponible. '
      'Choisissez-en une autre ou réinitialisez les filtres.';
  static const resetFilters = 'Réinitialiser les filtres';
  static const dropToRoot = 'Racine de l’inventaire';
  static const dragHint =
      'Ligne d’insertion = ordre. Sur un emplacement / contenant = y déposer.';
  static const moreActions = 'Plus d’actions';
  static const organizeReorderSuccess = 'Ordre mis à jour.';
  static const organizeReorderError = 'Impossible de modifier l’ordre.';
  static const withdrawFromInventory = 'Retirer de l’inventaire';
  static const chooseWithdrawalReason = 'Motif du retrait';
  static const withdrawalReasonRequired = 'Choisissez un motif de retrait.';
  static const continueAction = 'Continuer';
  static const confirmWithdraw = 'Confirmer le retrait ?';
  static const withdrawConfirmation =
      'Ce bien disparaîtra de l’inventaire actif et restera consultable '
      'dans l’historique avec son motif et sa date.';
  static const withdraw = 'Retirer';
  static const withdrawing = 'Retrait…';
  static const withdrawSuccess = 'Bien retiré de l’inventaire.';
  static const withdrawError = 'Impossible de retirer ce bien. Réessayez.';
  static const cannotWithdrawWithChildren =
      'Retirez d’abord le contenu de ce bien-contenant.';
  static const cannotDeleteWithChildren =
      'Supprimez d’abord le contenu de cet élément.';
  static const withdrawHasChildren =
      'Ce bien-contenant contient encore des éléments. '
      'Déplacez ou traitez d’abord son contenu, puis reprenez le retrait.';
  static const withdrawNotAllowed =
      'Seuls les biens et biens-contenants vides peuvent être retirés.';
  static const confirmDelete = 'Supprimer définitivement ?';
  static const deleteConfirmation =
      'Cette suppression est définitive. Aucun historique ne sera conservé.';
  static const confirmDeleteFilledSheetTitle = 'Confirmer la suppression';
  static const deleteFilledSheetConfirmation =
      'La fiche de cet élément contient des informations renseignées qui '
      'seront définitivement perdues.';
  static const deleteFilledActionConfirmation =
      'La fiche de cette action contient des informations associées '
      '(précisions ou rappel) qui seront définitivement perdues.';
  static const confirmDeleteAction = 'Supprimer définitivement';
  static const delete = 'Supprimer';
  static const deleting = 'Suppression…';
  static const deleteSuccess = 'Fiche supprimée définitivement.';
  static const deleteError = 'Impossible de supprimer cette fiche. Réessayez.';
  static const permanentRootProtected =
      'L’emplacement Inventaire ne peut pas être supprimé ni déplacé.';
  static const systemLocationProtected =
      'L’emplacement « À classer » est un emplacement système. '
      'Il ne peut pas être renommé, déplacé, converti ni supprimé.';
  static const permanentRootRejectsSimpleItem =
      'Inventaire ne peut contenir directement que des emplacements '
      'ou des biens-contenants. Placez les biens simples dans un emplacement '
      'ou un contenant.';
  static String duplicateGoodsName({String? locationLabel}) {
    if (locationLabel == null || locationLabel.trim().isEmpty) {
      return 'Un bien ou bien-contenant porte déjà ce nom. '
          'Qualifiez le nom pour en créer un autre.';
    }
    return 'Un bien ou bien-contenant porte déjà ce nom '
        '(emplacement : $locationLabel). '
        'Qualifiez le nom pour en créer un autre, ou associez l’existant.';
  }

  static const deleteHasChildren =
      'Cet élément contient encore d’autres éléments. '
      'Déplacez ou traitez d’abord son contenu, puis reprenez la suppression.';
  static const historyLoading = 'Chargement de l’historique…';
  static const historyEmpty = 'Aucun bien n’a été retiré.';
  static const historyReadError =
      'Impossible de charger l’historique. Réessayez.';
  static const historyDetailsTitle = 'Fiche historique';
  static const historyDetailsLoading = 'Chargement de la fiche historique…';
  static const historyDetailsReadError =
      'Impossible de charger cette fiche historique.';
  static const historyUnavailable = 'Ce bien retiré n’est plus disponible.';
  static const withdrawalReason = 'Motif de retrait';
  static const withdrawnAt = 'Date de retrait';
  static const withdrawalReasonLoss = 'Perte';
  static const withdrawalReasonDonation = 'Don';
  static const withdrawalReasonBreakage = 'Bris';
  static const withdrawalReasonSale = 'Vente';

  static const backupProtectionTitle = 'État de protection';
  static const backupLocationTitle = 'Emplacement des sauvegardes';
  static const saveInventory = 'Sauvegarder l’inventaire';
  static const saveAllProfiles = 'Sauvegarder tous les profils';
  static String saveProfile(InventoryProfile profile) =>
      'Sauvegarder ${profileLabel(profile)}';
  static const backupChooseFolder = 'Choisir l’emplacement';
  static const backupChangeFolder = 'Modifier l’emplacement';
  static const backupOpenFolder = 'Ouvrir le dossier';
  static const backupFolderMissing =
      'Aucun dossier dédié n’est encore choisi. L’emplacement privilégié est '
      'Documents/Inventory/Sauvegardes.';
  static const backupFolderUnavailable =
      'Le dossier de sauvegarde n’est plus accessible. Choisissez-en un autre '
      'ou une destination pour ce fichier.';
  static const backupFolderOnDevice = 'Fichiers conservés sur cet appareil.';
  static const backupFolderExternal =
      'Copies sur un support ou un fournisseur externe.';
  static const backupFolderOpenFailed =
      'Impossible d’ouvrir le dossier. Son emplacement reste indiqué ci-dessus.';
  static const backupNoFile = 'Aucun fichier de sauvegarde disponible.';
  static const backupNeedsRefresh = 'Une nouvelle sauvegarde est nécessaire.';
  static const backupInvite =
      'Des données ont changé depuis la dernière sauvegarde. '
      'Vous pouvez les sauvegarder dans Paramètres.';
  static const backupSummaryNone = 'Aucune sauvegarde disponible';
  static const backupSummaryCurrent = 'Sauvegarde à jour';
  static const backupSummaryStale = 'Sauvegarde à actualiser';
  static const backupSummaryInaccessible = 'Sauvegarde inaccessible';
  static String backupLastSaved(String day) => 'Dernière sauvegarde : $day.';
  static String backupFileReady(String name, {required bool onDevice}) =>
      onDevice
      ? 'Fichier disponible sur l’appareil : $name.'
      : 'Fichier disponible hors de l’appareil : $name.';
  static String backupFileMissing(String name) =>
      'Fichier introuvable : $name.';
  static String backupKindLabel(String kind) => switch (kind) {
    'current' => 'À jour',
    'stale' => 'À actualiser',
    'inaccessible' => 'Inaccessible',
    _ => 'Aucune sauvegarde',
  };
  static String backupProfileResult(String label, String outcome) =>
      '$label : $outcome';
  static const backupOutcomeVerified = 'sauvegardé';
  static const backupOutcomeUnverified = 'écrit, non vérifié';
  static const backupOutcomeFailed = 'échec';
  static const backupOutcomeCancelled = 'annulé';
  static const backupOutcomeMissing = 'profil introuvable, rien n’a été créé';
  static const backupPrivacyTitle = 'Fichier non chiffré';
  static const backupPrivacyMessage =
      'La sauvegarde contient l’inventaire complet : emplacements, biens, '
      'stock, besoins, valeurs, historiques, préférences, photos et '
      'documents associés. Le fichier n’est pas chiffré : toute personne y '
      'ayant accès pourrait consulter ces informations. Le fournisseur choisi '
      'peut aussi copier ou synchroniser le fichier. L’empreinte SHA-256 '
      'détecte une altération accidentelle ; ce n’est ni un chiffrement ni '
      'une preuve d’authenticité.';
  static const backupContinue = 'Choisir une destination';
  static const backupExporting = 'Préparation de la sauvegarde…';
  static const backupVerified =
      'Export vérifié : le fichier a été écrit et relu avec succès.';
  static const backupWrittenUnverified =
      'Export écrit, mais non vérifiable : l’écriture s’est terminée sans '
      'erreur, mais le fournisseur n’a pas permis de relire le contenu distant. '
      'La conservation ou la validité distante n’est pas garantie.';
  static const backupFailed =
      'Export échoué. L’inventaire actif n’a pas été modifié. '
      'Un fichier partiel peut subsister chez le fournisseur.';
  static const backupCancelled = 'Export annulé.';
  static const backupRetry = 'Réessayer';
  static const restoreInventory = 'Restaurer une sauvegarde';
  static const restoreHelp =
      'Choisissez un fichier .invbackup. Après validation, la restauration '
      'remplacera entièrement l’inventaire local. Il ne s’agit pas d’une fusion.';
  static const restoreConfirmTitle = 'Remplacer l’inventaire ?';
  static const restoreConfirmLead =
      'La restauration remplacera tout l’inventaire local actuel. '
      'Les données actuelles ne seront pas fusionnées avec la sauvegarde.';
  static const restoreConfirmAction = 'Remplacer';
  static const restoreValidating = 'Validation de la sauvegarde…';
  static const restoreApplying = 'Restauration en cours…';
  static const restoreSuccess =
      'Restauration effectuée. L’inventaire a été remplacé.';
  static const restoreCancelled = 'Restauration annulée.';
  static const restoreRejected =
      'Fichier de sauvegarde invalide ou incompatible. '
      'L’inventaire actuel n’a pas été modifié.';
  static const restoreIncompatible =
      'Fichier incompatible ou non reconnu. '
      'L’inventaire actuel n’a pas été modifié.';
  static const restoreCorrupted =
      'Fichier de sauvegarde corrompu ou incomplet. '
      'L’inventaire actuel n’a pas été modifié.';
  static const restoreMediaMissing =
      'Médias manquants ou incohérents dans la sauvegarde. '
      'L’inventaire actuel n’a pas été modifié.';
  static const restoreFailed =
      'La restauration a échoué. L’inventaire actuel n’a pas été modifié '
      'ou sera rétabli au prochain démarrage si une interruption a eu lieu.';
  static const restoreRetry = 'Réessayer';
  static const recoveryNotApplied =
      'La restauration n’a pas été appliquée. Votre inventaire précédent '
      'est conservé.';
  static const recoveryCompleted = 'La restauration a été effectuée.';
  static const recoveryUnreliable =
      'L’inventaire n’a pas pu être vérifié. Les écritures sont bloquées. '
      'Conservez vos fichiers et restaurez depuis une sauvegarde valide.';
  static const recoveryAcknowledge = 'Continuer';

  static String restoreSummary({
    required String createdAtUtc,
    required int nodeCount,
    required int withdrawnCount,
  }) =>
      'Sauvegarde du $createdAtUtc\n'
      '$nodeCount élément(s), '
      '$withdrawnCount bien(s) retiré(s).';

  static const screenTitle = 'Vérification locale';
  static const persistenceCheckDescription =
      'Cette valeur sert uniquement à vérifier la persistance locale.';
  static const loading = 'Ouverture de la base locale…';
  static const databaseReady = 'Base locale prête.';
  static const databaseOpenError =
      'La base locale ne peut pas être ouverte. Fermez puis relancez '
      'l’application.';
  static const noSavedValue = 'Aucune valeur de vérification enregistrée.';
  static const savedValueLabel = 'Valeur enregistrée :';
  static const inputLabel = 'Valeur de vérification';
  static const save = 'Enregistrer';
  static const saving = 'Enregistrement…';
  static const saveSuccess = 'Valeur enregistrée.';
  static const saveError = 'La valeur n’a pas pu être enregistrée.';

  static String quantity(int value) => '× $value';
  static String contentCount(int value) => '($value)';
  static String viewNode(String name) => 'Fiche de $name';
  static String parentName(String name) => 'Dans : $name';
  static String cad(int cents) =>
      '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')} \$ CAD';
  static String compactFinancial(int quantity, int totalCents) =>
      '$quantity × ${cad(totalCents)}';
  static String compactSentimental(int quantity, int rating) =>
      '$quantity × ${sentimentalRating(rating)}';
  static const noFinancialTotal = 'Sans valeur financière';
  static const subtreeFinancialOverflowShort = 'Total hors limite';
  static String subtreeFinancialTotal(int cents) => cad(cents);
  static String sentimentalRating(int rating) => '$rating / 5';
  static String searchResultCount(int count) =>
      count <= 1 ? '$count résultat' : '$count résultats';
  static String searchResultDescription(
    NodeType type,
    int? count,
    String path,
  ) =>
      '${labelForNodeType(type)}${count != null && count > 1 ? ' · ${quantity(count)}' : ''}\n$path';
  static String initialItemValues(int quantity, int cents) =>
      'Quantité initiale : $quantity\n'
      'Valeur financière initiale : ${cad(cents)}';
  static String exampleForNodeType(NodeType type) => switch (type) {
    NodeType.location => 'Ex. : Appartement',
    NodeType.item => 'Ex. : Livre, Câble',
    NodeType.itemContainer => 'Ex. : Armoire, Boîte, Valise',
  };

  /// List trailing price, e.g. `25 $` or `1 250 $` (no decimals when whole).
  static String listPrice(int totalCents) {
    final dollars = totalCents ~/ 100;
    final formatted = dollars.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]} ',
    );
    return '$formatted \$';
  }

  static String historyReasonDate(
    WithdrawalReason? reason,
    DateTime? withdrawnAt,
  ) {
    final parts = <String>[];
    if (reason != null) parts.add(labelForWithdrawalReason(reason));
    if (withdrawnAt != null) {
      final local = withdrawnAt.toLocal();
      final day = local.day.toString().padLeft(2, '0');
      final month = local.month.toString().padLeft(2, '0');
      parts.add('$day/$month/${local.year}');
    }
    return parts.join(' · ');
  }

  static String labelForNodeType(NodeType type) => switch (type) {
    NodeType.location => locationType,
    NodeType.item => itemType,
    NodeType.itemContainer => itemContainerType,
  };

  static String labelForWithdrawalReason(WithdrawalReason reason) =>
      switch (reason) {
        WithdrawalReason.loss => withdrawalReasonLoss,
        WithdrawalReason.donation => withdrawalReasonDonation,
        WithdrawalReason.breakage => withdrawalReasonBreakage,
        WithdrawalReason.sale => withdrawalReasonSale,
      };

  static String formatDateTime(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }

  static String historyEntrySubtitle(
    NodeType type,
    WithdrawalReason? reason,
    DateTime? withdrawnAt,
  ) {
    final parts = <String>[labelForNodeType(type)];
    if (reason != null) parts.add(labelForWithdrawalReason(reason));
    if (withdrawnAt != null) parts.add(formatDateTime(withdrawnAt));
    return parts.join(' · ');
  }

  // —— Finition applicative (DEV-30) ——
  static const help = 'Aide';
  static const about = 'À propos';
  static const aboutTitle = 'À propos d’Inventory';
  static const aboutPublisher = 'ComeToM3';
  static const aboutDescription =
      'Inventory organise vos emplacements et vos biens sur cet appareil, '
      'sans compte et sans connexion requise pour l’usage quotidien.';
  static const aboutLocalTitle = 'Données et confidentialité';
  static const aboutLocalBody =
      'L’inventaire est stocké localement sur cet appareil. '
      'Vous contrôlez les sauvegardes et les restaurations via des fichiers '
      '.invbackup que vous choisissez. Conservez ces fichiers en lieu sûr : '
      'ils ne sont pas chiffrés par Inventory. '
      'La version distribuée ne demande pas de permission Internet pour '
      'fonctionner ; aucun compte ni synchronisation cloud n’est fourni.';
  static const aboutLicenses = 'Licences open source';
  static const aboutVersionUnavailable = 'Version indisponible';
  static String aboutVersionLine(String version, String build) =>
      'Version $version (build $build)';

  static const helpTitle = 'Aide';
  static const helpIntro =
      'Inventory tient la mémoire de ce que vous possédez, consommez, '
      'devez acheter, comptez faire, et de ce que vos acquisitions ont coûté. '
      'Cinq espaces se complètent : Biens, Stock, À acheter, Actions et Analyse. '
      'Chacun reste utile même si les autres sont peu remplis. '
      'Tout est conservé sur cet appareil.';
  static const helpSpacesTitle = 'Les cinq espaces';
  static const helpSpacesBody =
      '• Biens : lieux et objets, leur place et leur valeur actuelle.\n'
      '• Stock : produits et quantités restantes.\n'
      '• À acheter : besoins, jusqu’à l’acquisition vers Biens ou Stock.\n'
      '• Actions : intentions liées à un bien, avec un rappel si vous le souhaitez.\n'
      '• Analyse : acquisitions, documents et éléments immatériels, '
      'avec le coût payé, distinct de la valeur actuelle.\n'
      'La barre du bas change d’espace. Un balayage sur cette barre fait de même.';
  static const helpTreeTitle = 'Arbre et gestes communs';
  static const helpTreeBody =
      'Chaque espace s’organise en arbre. Le chevron ouvre ou ferme une branche. '
      'Un appui un peu plus long ouvre les informations de la ligne ; le crayon mène à la fiche.\n'
      'Le + d’une ligne, ou le bouton Ajouter, ouvre la création complète. '
      'Trois appuis rapides sur une ligne créent un frère, en ne demandant que le nom.\n'
      'Appui long, puis glisser : relâchez entre deux lignes pour changer l’ordre, '
      'ou sur un contenant pour changer de place.\n'
      'Balayez une ligne vers la droite pour les commandes : renommer, et selon l’espace retirer ou supprimer. '
      'Le balayage seul n’exécute rien : touchez ensuite la commande.';
  static const helpGoodsTitle = 'Biens';
  static const helpGoodsBody =
      'Un emplacement reçoit des enfants. Un bien simple est un objet. '
      'Un bien-contenant a sa propre valeur éventuelle et peut aussi contenir d’autres biens.\n'
      'La valeur actuelle se règle sur la ligne ou dans la fiche. '
      'Balayez un bien vers la gauche pour un objectif, pour créer une action, ou pour ouvrir son Analyse.\n'
      'La sous-ligne peut montrer la photo, les documents et, s’il y en a, les informations d’acquisition. '
      'Retirer un bien, avec un motif, le sort de l’inventaire sans l’effacer. '
      'Supprimer est réservé à une saisie faite par erreur ; les conséquences sont affichées avant confirmation.';
  static const helpStockTitle = 'Stock';
  static const helpStockBody =
      'Le Stock suit des produits, pas les biens durables. '
      'Le niveau restant se règle sur la ligne. '
      'L’historique d’un produit liste ses mouvements. '
      'Un produit de Stock n’entre pas dans Analyse.';
  static const helpBuyTitle = 'À acheter';
  static const helpBuyBody =
      'Un besoin décrit ce qu’il faut acquérir. '
      'Balayez-le vers la gauche, ou ouvrez sa fiche, pour l’acquérir vers Biens ou vers Stock. '
      'La destination se confirme sur l’écran d’acquisition. '
      'Vers Biens, un prix pour plusieurs unités demande si le montant vaut pour une unité ou pour toute la quantité. '
      'L’acquisition vers Biens apparaît aussitôt dans Analyse. '
      'L’abandon d’un besoin se fait depuis sa fiche.';
  static const helpActionsTitle = 'Actions et rappels';
  static const helpActionsBody =
      'Une action est une intention liée à un bien. '
      'Trois appuis sur une action créent une action sœur pour le même bien.\n'
      'Un rappel se règle depuis la ligne, la fiche ou la cloche. '
      'La cloche réunit les rappels à échéance. Vu et Consulter les prennent en compte ; Consulter ouvre la fiche. '
      'Les notifications dépendent des autorisations Android. Paramètres › Rappels et notifications en montre un aperçu et l’état de chaque capacité.';
  static const helpAnalysisTitle = 'Analyse, acquisitions et documents';
  static const helpAnalysisBody =
      'Analyse montre les biens qui ont une acquisition ou une preuve d’achat, '
      'et les regroupements ou éléments que vous y organisez. '
      'Un bien qui porte un élément, sans acquisition propre, n’a pas les mêmes commandes qu’un bien acquis.\n'
      'Le montant affiché est un coût d’acquisition, dans sa devise. '
      'Un signe indique un total partiel, une valeur à vérifier ou un montant inconnu. '
      'Le détail exact est dans la consultation.\n'
      'Une acquisition se crée ou se corrige depuis la consultation du bien. '
      'Un document s’ajoute depuis un bien, qualifié facture ou autre document. '
      'Le dissocier conserve l’original : sans autre lien, il passe dans « À traiter ». '
      'Seul un effacement explicite, confirmé, supprime le fichier.\n'
      'Terminer retire un élément de l’arbre actif et conserve acquisitions et documents. '
      '« Services » reçoit un élément créé sans autre place.';
  static const helpHistoryTitle = 'Historique';
  static const helpHistoryBody =
      'L’historique des Biens liste les biens retirés. '
      'Celui d’Analyse liste les biens retirés et les éléments terminés. '
      'Le Stock a l’historique des mouvements de chaque produit.';
  static const helpBackupTitle = 'Sauvegarde';
  static const helpBackupBody =
      'Dans Paramètres, l’état de protection de chaque profil existant indique '
      'si une sauvegarde est à jour, à actualiser, inaccessible ou absente. '
      'Un historique d’export ne suffit pas : le fichier doit encore être '
      'disponible. Vous pouvez sauvegarder un profil ou tous les profils ; '
      'chaque profil produit son propre fichier .invbackup, de préférence dans '
      'Documents/Inventory/Sauvegardes. La restauration porte sur le profil '
      'actif et remplace tout son inventaire (pas de fusion). Les fichiers ne '
      'sont pas chiffrés par Inventory.';
  static const helpProfilesTitle = 'Profils';
  static const helpProfilesBody =
      'Deux inventaires indépendants : Domestique et Entreprise. Le profil '
      'actif est indiqué sous le titre ; changez-le dans Paramètres › Profil. '
      'La cloche réunit les rappels des deux profils : Consulter ouvre le '
      'profil du rappel.';
  static const migrationBlockedIntegrity =
      'L’inventaire n’a pas pu être vérifié. La mise à jour n’a pas commencé. '
      'Aucune donnée n’a été modifiée.';
  static const migrationBlockedRestore =
      'Une restauration est inachevée. La mise à jour attend qu’elle soit '
      'résolue. Aucune donnée n’a été modifiée.';
  static const migrationBlockedSpace =
      'L’espace disponible ne suffit pas pour préparer la mise à jour. '
      'Aucune donnée n’a été modifiée. Libérez de l’espace, puis relancez '
      'l’application.';
  static const migrationBlockedWrite =
      'L’inventaire ne peut pas être écrit sur cet appareil. La mise à jour '
      'n’a pas commencé. Aucune donnée n’a été modifiée.';
  static const migrationBlockedCopy =
      'La copie de sûreté n’a pas pu être constituée ni vérifiée. '
      'Aucune donnée n’a été modifiée.';

  // --- Analyse (V5-DEV-03): read-only consultation ---
  static const analysisEmpty = 'Aucune acquisition enregistrée dans ce profil.';
  static const analysisReadError = 'Impossible de charger Analyse.';
  static const analysisRepriseIncomplete =
      'La reprise des achats existants n’a pas abouti : Analyse peut être '
      'incomplète.';
  static const analysisRepriseRetry = 'Relancer la reprise';
  static const analysisRepriseRetryFailed =
      'La reprise n’a pas abouti. Analyse reste incomplète.';
  static String analysisRepriseEventsWithoutGood(int count) => count <= 1
      ? '$count achat d’À acheter sans bien existant n’a pas été repris.'
      : '$count achats d’À acheter sans bien existant n’ont pas été repris.';
  static const analysisPending = 'À traiter';
  static const analysisPendingNote =
      'Documents associés à aucun bien ni à aucune acquisition.';
  static const analysisUnknownAmount = 'montant inconnu';
  static const analysisNoAmount = 'Aucun montant';
  static const analysisNotProvided = 'Non renseigné';
  static const analysisStateIncomplete = 'incomplet';
  static const analysisStateUncertain = 'à vérifier';
  static const analysisStateComputed = 'calculé';
  static const analysisStateCorrected = 'corrigé';
  static const analysisStateProposed = 'proposé';
  static const analysisOtherCurrencies = 'autres devises';
  static const analysisOwnCost = 'Coût propre';
  static const analysisBranchCost = 'Branche';
  static const analysisCostNote =
      'Coût d’acquisition payé, distinct de la valeur actuelle.';
  static const analysisHostNote =
      'Porte des éléments d’Analyse ; aucune acquisition propre.';
  static const analysisAncestorNote =
      'Position commune avec Biens ; aucune acquisition propre.';
  static const analysisGroupingNote = 'Regroupement d’Analyse.';
  static const analysisAcquisitions = 'Acquisitions';
  static const analysisDocuments = 'Documents';
  static const analysisShared = 'acquisition partagée';
  static String analysisShare(String amount) => 'part de cet élément : $amount';
  static const analysisPossibleDuplicate = 'doublon possible';
  static const analysisActiveLines = 'Éléments actifs';
  static const analysisHistoricalLinesInActive =
      'Éléments retirés ou terminés des mêmes acquisitions';
  static const analysisUnattributedLines = 'Lignes non attribuées';
  static const analysisNonVentilated = 'Non ventilé (taxes, frais, écarts)';
  static const analysisActiveTotal = 'Total des acquisitions actives';
  static const analysisUnassignedTotal = 'Acquisitions sans élément';
  static const analysisHistoricalTotal = 'Dépenses historiques';
  static const analysisCumulativeTotal = 'Dépenses cumulées';
  static const analysisUndatedTotal = 'dont non datées';
  static const analysisAcquisition = 'Acquisition';
  static const analysisDate = 'Date';
  static const analysisSupplier = 'Fournisseur ou lieu';
  static const analysisReference = 'Référence';
  static const analysisCurrency = 'Devise';
  static const analysisLines = 'Lignes';
  static const analysisUnattributed = 'Non attribuée';
  static const analysisQuantity = 'Quantité';
  static const analysisUnitAmount = 'Prix unitaire';
  static const analysisLineAmount = 'Montant';
  static const analysisLineTax = 'Taxe';
  static const analysisLineCost = 'Coût';
  static const analysisSubtotal = 'Sous-total';
  static const analysisTax = 'Taxes';
  static const analysisFees = 'Frais';
  static const analysisTotal = 'Total';
  static const analysisProvenance = 'Provenance';
  static const analysisReviewState = 'État';
  static const analysisUndated = 'Non datée';
  static const analysisPurchaseProof = 'facture ou reçu';
  static const analysisSubjectWithdrawn = 'retiré';
  static const analysisSubjectEnded = 'terminé';
  static const analysisReviewToReview = 'À vérifier';
  static const analysisReviewConfirmed = 'Établie';
  static const analysisReviewProposed = 'Proposée';
  static const analysisOriginManual = 'Saisie manuelle';
  static const analysisOriginDocument = 'Document';
  static const analysisOriginToBuy = 'Achat d’À acheter';
  static const analysisOriginLegacy =
      'Anciens champs d’achat du bien (reprise)';
  static const analysisOriginEngine = 'Proposition du moteur';
  static const analysisReasonPriceScope =
      'Le prix repris peut couvrir une unité ou toute la quantité.';
  static String analysisReasonInvalidDate(String original) =>
      'Date d’origine illisible : « $original ».';
  static const analysisDuplicateNote =
      'Doublon possible : les deux acquisitions ne sont comptées qu’une fois '
      'jusqu’à confirmation.';
  static const analysisDuplicateWith = 'Voir l’autre acquisition';
  static const analysisAcquisitionMissing = 'Cette acquisition n’existe plus.';
  static const analysisHistoryEmpty =
      'Aucune acquisition de bien retiré, d’élément terminé ou sans élément.';
  static const analysisHistoricalAcquisitions =
      'Biens retirés et éléments terminés';
  static const analysisUnassignedAcquisitions = 'Acquisitions sans élément';
  static const analysisTotals = 'Dépenses';

  // --- Analyse (V5-DEV-04): acquisitions and documents ---
  static const analysisCommand = 'Analyse';
  static const documentsIndicator = 'Documents associés';
  static const acquisitionIndicator = 'Informations d’acquisition';
  static const analysisGrouping = 'Regroupement';
  static const analysisElement = 'Élément';
  static const analysisGroupingExample = 'Ex. : Logiciels';
  static const analysisElementExample = 'Ex. : Hébergement web';
  static const analysisMove = 'Déplacer';
  static const analysisMoveTitle = 'Déplacer dans Analyse';
  static const analysisMoveIncompatible =
      'Cette destination n’est pas compatible.';
  static const analysisEndTitle = 'Terminer cet élément ?';
  static const analysisEndBody =
      'Il quitte l’arborescence active. Son identité, ses acquisitions et ses '
      'documents restent dans l’historique.';
  static const analysisEndSuccess = 'Élément terminé.';
  static const analysisEndHasChildren =
      'Terminez ou déplacez d’abord ce qu’il contient.';
  static const analysisChooseDestination = 'Choisir la destination';
  static const analysisNewAcquisition = 'Nouvelle acquisition';
  static const analysisEditAcquisition = 'Modifier l’acquisition';
  static const analysisOpenSubject = 'Acquisitions et documents';
  static const analysisOpenGoodSheet = 'Fiche du bien';
  static const analysisPosition = 'Position';
  static const analysisNotMember =
      'Aucune acquisition ni preuve d’achat : ce bien n’apparaît pas encore '
      'dans Analyse.';
  static const analysisNoDocument = 'Aucun document.';
  static const analysisAddLine = 'Ajouter une ligne';
  static const analysisRemoveLine = 'Retirer la ligne';
  static const analysisLineSubject = 'Élément';
  static const analysisChooseSubject = 'Choisir l’élément';
  static const analysisDescription = 'Description';
  static const analysisUnit = 'Unité';
  static const analysisDateClear = 'Effacer la date';
  static const analysisAmountInvalid =
      'Montant invalide : utilisez des chiffres, avec une virgule ou un point.';
  static const analysisQuantityInvalid =
      'Quantité invalide : un nombre supérieur à zéro.';
  static const analysisUnitWithoutQuantity = 'Une unité demande une quantité.';
  static const analysisCurrencyInvalid =
      'Devise invalide : trois lettres (CAD, USD, EUR…).';
  static const analysisSubjectUnavailable =
      'Cet élément n’est plus disponible.';
  static const analysisSaveError =
      'Impossible d’enregistrer cette acquisition.';
  static const analysisDiscardTitle = 'Abandonner cette acquisition ?';
  static const analysisEditDiscardTitle = 'Abandonner les modifications ?';
  static const analysisDeleteAcquisition = 'Supprimer l’acquisition';
  static const analysisDeleteAcquisitionTitle = 'Supprimer cette acquisition ?';
  static String analysisDeleteAcquisitionBody({
    required int elements,
    required int documents,
    required List<String> leaving,
  }) => [
    elements > 1
        ? 'Ses lignes concernent $elements éléments : toutes sont supprimées.'
        : 'Ses lignes sont supprimées.',
    if (documents > 0)
      documents == 1
          ? 'Son document est conservé ; sans autre association, il passe '
                'dans « À traiter ».'
          : 'Ses $documents documents sont conservés ; sans autre '
                'association, ils passent dans « À traiter ».',
    if (leaving.isNotEmpty) analysisLeavingSentence(leaving),
  ].join('\n\n');
  static const analysisDeleteError =
      'Impossible de supprimer cette acquisition.';
  static const analysisConfirmDistinct = 'Ce ne sont pas des doublons';
  static const analysisKeepThisOne = 'Garder l’autre, supprimer celle-ci';
  static const analysisDistinctConfirmed =
      'Les deux acquisitions sont comptées.';
  static const analysisOriginalValue = 'valeur d’origine';
  static String analysisCorrectedFrom(String original, String provenance) =>
      'Valeur d’origine : $original ($provenance).';
  static String analysisLeavingSentence(List<String> names) => names.length == 1
      ? '« ${names.single} » n’aura plus ni acquisition ni preuve d’achat : '
            'il sortira d’Analyse.'
      : '${names.map((n) => '« $n »').join(', ')} n’auront plus ni '
            'acquisition ni preuve d’achat : ils sortiront d’Analyse.';
  static const analysisLeavingTitle = 'Sortie d’Analyse';
  static const analysisContinue = 'Continuer';

  // Documents: qualification, association, conservation (R1, I7).
  static const documentPurchaseProof = 'Facture ou reçu d’achat';
  static const documentOther = 'Autre document';
  static const documentUnqualified = 'Non qualifié';
  static String documentQualificationLabel(DocumentQualification q) =>
      switch (q) {
        DocumentQualification.purchaseProof => documentPurchaseProof,
        DocumentQualification.other => documentOther,
        DocumentQualification.unqualified => documentUnqualified,
      };
  static const documentOpen = 'Ouvrir';
  static const documentQualifyAs = 'Qualifier';
  static const documentDissociate = 'Dissocier';
  static const documentDissociateTitle = 'Dissocier ce document ?';
  static const documentDissociateBody =
      'Le document reste conservé. Sans autre association, il passe dans '
      '« À traiter » d’Analyse.';
  static const documentDissociateSheetBody =
      'La dissociation sera appliquée à l’enregistrement de la fiche. Le '
      'document reste conservé ; sans autre association, il passe dans '
      '« À traiter » d’Analyse.';
  static const documentAssociateGood = 'Associer à un bien ou un élément';
  static const documentAssociateAcquisition = 'Associer à une acquisition';
  static const documentPrepareAcquisition = 'Préparer une acquisition';
  static const documentDelete = 'Supprimer définitivement';
  static const documentDeleteTitle = 'Supprimer ce document ?';
  static String documentDeleteBody({
    required List<String> targets,
    required List<String> leaving,
  }) => [
    'L’original et son fichier seront définitivement supprimés.',
    if (targets.isNotEmpty)
      'Associations retirées : ${targets.join(', ')}.'
    else
      'Ce document n’est associé à rien.',
    if (leaving.isNotEmpty) analysisLeavingSentence(leaving),
  ].join('\n\n');
  static const documentDeleted = 'Document supprimé.';
  static const documentActionError = 'Impossible de modifier ce document.';
  static const documentAssociations = 'Associations';
  static const documentNoAcquisition = 'Aucune acquisition à associer.';
  static const documentAdd = 'Ajouter un document';
  static const documentLinkPending = 'Associer un document « À traiter »';
  static String documentAcquisitionTarget(String summary) =>
      'acquisition $summary';

  // Error deletion of a good: consequences shown before confirmation (S-50).
  static String deletionImpact(NodeDeletionImpact impact) => [
    if (impact.removedAcquisitions > 0)
      impact.removedAcquisitions == 1
          ? 'Son acquisition sera supprimée.'
          : 'Ses ${impact.removedAcquisitions} acquisitions seront '
                'supprimées.',
    if (impact.sharedAcquisitions > 0)
      impact.sharedAcquisitions == 1
          ? 'Une acquisition partagée perdra seulement les lignes de ce bien.'
          : '${impact.sharedAcquisitions} acquisitions partagées perdront '
                'seulement les lignes de ce bien.',
    if (impact.keptDocuments > 0)
      impact.documentsToPending == 0
          ? 'Ses documents sont conservés.'
          : impact.documentsToPending == 1
          ? 'Ses documents sont conservés ; 1 passe dans « À traiter ».'
          : 'Ses documents sont conservés ; ${impact.documentsToPending} '
                'passent dans « À traiter ».',
    if (impact.rehostedElements > 0)
      impact.rehostedElements == 1
          ? 'L’élément d’Analyse qu’il porte passe dans « Services ».'
          : 'Les ${impact.rehostedElements} éléments d’Analyse qu’il porte '
                'passent dans « Services ».',
  ].join('\n');

  // Purchase from À acheter: what the paid price covers (S-13).
  static const paidPriceScope = 'Le prix payé couvre';
  static const paidPriceUnit = 'Une unité';
  static const paidPriceTotal = 'Toute la quantité';
  static const paidPriceScopeRequired =
      'Précisez si le prix payé couvre une unité ou toute la quantité.';
}
