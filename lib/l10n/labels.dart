import 'package:material_ui/material_ui.dart';

import '../features/builder/domain/prompt_sections.dart';
import '../features/create/domain/prompt_type.dart';
import '../features/result/providers.dart';
import 'app_localizations.dart';

extension SectionKeyUi on SectionKey {
  String label(AppLocalizations l) => switch (this) {
    SectionKey.role => l.sectionRole,
    SectionKey.context => l.sectionContext,
    SectionKey.task => l.sectionTask,
    SectionKey.format => l.sectionFormat,
    SectionKey.examples => l.sectionExamples,
    SectionKey.constraints => l.sectionConstraints,
  };

  String hint(AppLocalizations l) => switch (this) {
    SectionKey.role => l.hintRole,
    SectionKey.context => l.hintContext,
    SectionKey.task => l.hintTask,
    SectionKey.format => l.hintFormat,
    SectionKey.examples => l.hintExamples,
    SectionKey.constraints => l.hintConstraints,
  };

  IconData get icon => switch (this) {
    SectionKey.role => Icons.person_outline,
    SectionKey.context => Icons.info_outline,
    SectionKey.task => Icons.checklist,
    SectionKey.format => Icons.view_list_outlined,
    SectionKey.examples => Icons.lightbulb_outline,
    SectionKey.constraints => Icons.block,
  };

  Color get accent => switch (this) {
    SectionKey.role => const Color(0xFF6366F1),
    SectionKey.context => const Color(0xFF0D9488),
    SectionKey.task => const Color(0xFFEA580C),
    SectionKey.format => const Color(0xFF2563EB),
    SectionKey.examples => const Color(0xFFD97706),
    SectionKey.constraints => const Color(0xFFE11D48),
  };
}

extension PromptTypeUi on PromptType {
  String label(AppLocalizations l) => switch (this) {
    PromptType.auto => l.typeAuto,
    PromptType.standard => l.typeStandard,
    PromptType.research => l.typeResearch,
    PromptType.writing => l.typeWriting,
    PromptType.planning => l.typePlanning,
    PromptType.agent => l.typeAgent,
    PromptType.image => l.typeImage,
    PromptType.video => l.typeVideo,
    PromptType.code => l.typeCode,
    PromptType.automation => l.typeAutomation,
  };

  String description(AppLocalizations l) => switch (this) {
    PromptType.auto => l.typeAutoDesc,
    PromptType.standard => l.typeStandardDesc,
    PromptType.research => l.typeResearchDesc,
    PromptType.writing => l.typeWritingDesc,
    PromptType.planning => l.typePlanningDesc,
    PromptType.agent => l.typeAgentDesc,
    PromptType.image => l.typeImageDesc,
    PromptType.video => l.typeVideoDesc,
    PromptType.code => l.typeCodeDesc,
    PromptType.automation => l.typeAutomationDesc,
  };
}

extension GenErrorUi on GenErrorKind {
  String message(AppLocalizations l) => switch (this) {
    GenErrorKind.network => l.errNetwork,
    GenErrorKind.key => l.errKey,
    GenErrorKind.quota => l.errQuota,
    GenErrorKind.timeout => l.errTimeout,
    GenErrorKind.invalid => l.errInvalid,
    GenErrorKind.generic => l.errGeneric,
  };
}
