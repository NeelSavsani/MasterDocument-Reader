# Project Instructions — Master Document Reader (MDR)

GLOBAL THEME RULE:

Master Document Reader supports Light Mode and Dark Mode through its centralized AppTheme and AppColors architecture.

Whenever a new screen, widget, dialog, bottom sheet, or component is created or modified:

- It must support both Light Mode and Dark Mode.
- Use semantic colors from app_colors.dart and AppTheme.
- Do not introduce hardcoded theme-dependent colors.
- Preserve intentional fixed colors used for document content, user annotations, file-type icons, and branding.
- Ensure text, icons, borders, backgrounds, and controls remain readable in both modes.
- Do not create independent theme state or duplicate theme controllers.
- Always use the existing global theme configuration.
