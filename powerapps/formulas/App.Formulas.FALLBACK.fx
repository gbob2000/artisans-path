// =====================================================================
// FALLBACK – use ONLY if App.Formulas (named formulas) isn't available.
// Paste this at the TOP of App.OnStart, above the contents of App.OnStart.fx.
// Then: Tree view > App > "..." > Run OnStart (Studio doesn't run it on paste).
// The names are identical, so no screen formula needs to change.
// =====================================================================
Set(gblColorPrimary,      ColorValue("#00308F"));
Set(gblColorPrimaryDark,  ColorValue("#00205B"));
Set(gblColorPrimaryLight, ColorValue("#E6ECF7"));
Set(gblColorBg,           ColorValue("#F4F6F8"));
Set(gblColorSurface,      ColorValue("#FFFFFF"));
Set(gblColorText,         ColorValue("#1F2933"));
Set(gblColorMuted,        ColorValue("#5F6B7A"));
Set(gblColorBorder,       ColorValue("#C9D1DA"));
Set(gblColorSuccess,      ColorValue("#2E7D32"));
Set(gblColorWarn,         ColorValue("#8A5300"));
Set(gblColorDanger,       ColorValue("#B3261E"));
Set(gblColorOverlay,      RGBA(0, 0, 0, 0.45));
Set(gblFont,              Font.'Segoe UI');
Set(gblRadius,            6);
Set(gblAppName,           "Mission Ready");
Set(gblAppTagline,        "From Chaos to Completion");
Set(gblPickThreshold,     3);
Set(gblWipLimit,          3);
Set(gblNoticeVersion,     1);
Set(gblMaxIdeas,          200);
Set(gblMaxTasks,          300);
Set(gblReturnWindowDays,  14);
// gblPhases and gblNoticeText: copy the Table(...) and the text from
// App.Formulas.fx and wrap each in Set(name, ...);  for example:
//   Set(gblPhases, Table( {Num: 1, ...}, ... ));
//   Set(gblNoticeText, "What this app stores: ..." & Char(10) & ... );
