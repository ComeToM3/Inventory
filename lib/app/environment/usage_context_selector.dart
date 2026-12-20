import '../../core/environment/environment_catalog.dart';
import '../app_strings.dart';

String usageContextLabel(UsageContext context) => switch (context) {
  UsageContext.personal => AppStrings.contextPersonal,
  UsageContext.professional => AppStrings.contextProfessional,
  UsageContext.business => AppStrings.contextBusiness,
  UsageContext.organization => AppStrings.contextOrganization,
};
