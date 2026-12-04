// =====================================================================
// Mission Ready – App.Formulas (named formulas)
// Where: Tree view > App > property dropdown "Formulas" > paste all.
// To rebrand, change the colours here only. Every screen reads them.
// If "Formulas" isn't in the App property list, use App.Formulas.FALLBACK.fx.
// =====================================================================

// ---------- Theme ----------
gblColorPrimary      = ColorValue("#00308F");   // buttons, headings, active step
gblColorPrimaryDark  = ColorValue("#00205B");   // hover / pressed
gblColorPrimaryLight = ColorValue("#E6ECF7");   // selected rows, soft highlights
gblColorBg           = ColorValue("#F4F6F8");   // screen background
gblColorSurface      = ColorValue("#FFFFFF");   // cards, dialogs, inputs
gblColorText         = ColorValue("#1F2933");   // body text
gblColorMuted        = ColorValue("#5F6B7A");   // secondary text (contrast 5:1 on bg)
gblColorBorder       = ColorValue("#C9D1DA");   // borders, dividers
gblColorSuccess      = ColorValue("#2E7D32");
gblColorWarn         = ColorValue("#8A5300");
gblColorDanger       = ColorValue("#B3261E");
gblColorOverlay      = RGBA(0, 0, 0, 0.45);     // behind dialogs
gblFont              = Font.'Segoe UI';
gblRadius            = 6;

// ---------- Settings ----------
gblAppName          = "Mission Ready";
gblAppTagline       = "From Chaos to Completion";
gblPickThreshold    = 3;    // PICK chart: a score of 3 or more counts as "high"
gblWipLimit         = 3;    // Phase 4: warn when Doing has more than this
gblNoticeVersion    = 1;    // raise by 1 to make everyone re-acknowledge the notice
gblMaxIdeas         = 200;  // per project (keeps local collections well under 2,000)
gblMaxTasks         = 300;  // per project
gblReturnWindowDays = 14;   // repeat-engagement window (used by admin metrics)

// ---------- Phases (name + 2–3 sentence technique refresher) ----------
gblPhases = Table(
    {Num: 1, Short: "Define",     Name: "Define & Generate",
     Help: "Go wide first: write down every idea without judging it. Quantity beats quality at this stage. Then go narrow: group similar ideas, pick the few worth pursuing, and frame the problem as a How Might We question that points at an outcome, not a solution."},
    {Num: 2, Short: "Prioritize", Name: "Prioritize",
     Help: "Score each idea for impact (how much it moves your outcome) and ease (how doable it is with what you have). The PICK chart sorts them: Implement high-impact easy ideas now, Challenge high-impact hard ones, treat low-impact easy ones as Possible, and Kill the rest. Then group the keepers into sprints."},
    {Num: 3, Short: "Break Down", Name: "Break Down",
     Help: "Lotus Blossom puts one idea in the centre and asks for eight pieces that would make it real. Each petal becomes a task. Give every task a Definition of Done so you'll know, without debate, when it's finished."},
    {Num: 4, Short: "Execute",    Name: "Execute & Monitor",
     Help: "Only pull a task into Doing when you have room. Finishing beats starting. Keep Doing small and move a task to Done only when it meets its Definition of Done."},
    {Num: 5, Short: "Outputs",    Name: "Outputs",
     Help: "Capture what you set out to do, what you did and what you learned in a one-page report. Use it to brief your leadership, hand the work off, or plan your next project."}
);

// ---------- First-run notice (have your Privacy Act/PII monitor review this) ----------
gblNoticeText =
    "What this app stores: the projects, ideas, tasks and coaching requests you create, with your name and the dates you were active." & Char(10) & Char(10) &
    "Who can see it: you, and the Mission Ready program administrators. Other participants cannot see your work." & Char(10) & Char(10) &
    "How it's used: administrators look at overall participation (for example, how many projects reach each phase) to improve the course. Nobody will contact you because of your activity. You'll only hear from a coach if you request coaching." & Char(10) & Char(10) &
    "Do not enter CUI, classified information, or personal information (PII) about anyone." & Char(10) & Char(10) &
    "You can archive a project at any time. To have your data deleted, contact the program administrator.";
