# 00 – Architecture: Mission Ready Project Development & Coaching Platform

**Status:** Sprint 0 draft, waiting for review
**Scope:** decisions, data model, licensing check, delegation review, risks, tenant checks, and open questions.

> Sample data in this repo is fictional throughout. Do not put real names, units or CUI into test items.

---

## 1. Summary

| Layer | Choice | Why |
|---|---|---|
| Data | 6 SharePoint lists (plus 1 optional library) on one dedicated site | Standard connector, no Dataverse, and site owners can build it in the UI |
| Privacy | List-level item permissions (read and edit own items only); admins are site owners | SharePoint enforces it on the server, so the app can't bypass it |
| App | One canvas app with classic controls in responsive containers, and theme in `App.Formulas` | Classic controls are the most stable option on gov clouds, and containers make the layout mobile-friendly |
| Automation | 3 cloud flows, all on standard connectors | Coaching notice, weekly digest and PDF report |
| Monitoring | SharePoint list views plus the weekly digest email | Passive, admin-only, no extra licences |
| ALM | **No solutions** (they need Dataverse). The app and flows live directly in the environment | Meets the "no Dataverse" rule. See risk R-10 |

---

## 2. Changes to your data model, with reasons

I kept your model and made 10 changes. Each one fixes a specific problem.

| # | Change | Reason |
|---|---|---|
| C1 | **Moved `NoticeAcknowledged` off MR_Projects into a new `MR_UserSettings` list** (one row per user) | The acknowledgement belongs to the person, not a project. A new user with no projects would have nowhere to store it, and it would have to be repeated on every project. A separate row also lets you store `NoticeVersion`, so if the notice wording changes you can make everyone re-acknowledge. |
| C2 | **`CurrentPhase` is a Number (1–5), not a Choice** | Choice values are text. Comparisons such as `CurrentPhase >= 3` on a Choice aren't delegable and need a `Value()` conversion. A Number delegates and sorts correctly. |
| C3 | **Added `MaxPhaseReached` (Number) to MR_Projects** | The "% reaching each phase" metric can't come from `CurrentPhase`, because users move back and forth between phases. `MaxPhaseReached` only goes up. |
| C4 | **Added `ReturnVisitDate` (DateTime) to MR_Projects** | Repeat engagement means "came back on a different day within 14 days of creation", which can't be worked out from `LastActivity` because it is overwritten. For example, a return on day 3 followed by one on day 30 leaves only day 30. `ReturnVisitDate` is set **once**, the first time the owner opens the project on a calendar day other than the day it was created. |
| C5 | **Added `HMWAction`, `HMWWho`, `HMWOutcome` (text) to MR_Projects** | The guided How Might We builder needs its three parts stored so the user can edit them later. `HMWStatement` stays as the assembled sentence. |
| C6 | **Split the ideas' "Group/Sprint" column into `ClusterName` (Phase 1) and `SprintGroup` (Phase 2)** | Phase 1 clustering and Phase 2 sprint assignment are different groupings. A `/` in a column name also produces an unreadable internal name. |
| C7 | **Added `PetalPosition` (1–8) to MR_Ideas, and `FocusIdeaID` to MR_Projects** | Without a position, the Lotus layout reshuffles every time it loads. `FocusIdeaID` lets the user come back to the Lotus they were working on. |
| C8 | **Added `ProjectTitle` (text snapshot) and `ClosedDate` to MR_CoachingRequests** | The coaching email can then show the project name without a second lookup. It also means a future coach can read a request **without needing access to MR_Projects** (see §6). |
| C9 | **Added `ReportCount` and `LastReportDate` to MR_Projects** | These count Phase 5 usage, which shows people applying the techniques, without anyone opening the PDFs. |
| C10 | **MR_Reports library: decision needed** (§11, Q3) | Document libraries **don't support** the "read/edit only own items" setting, because it only exists on lists. As written, every participant would see every report. |

---

## 3. Data model

All relationships use Number columns (`ProjectID`, `IdeaID`, `ParentIdeaID`) that hold the SharePoint `ID` of the parent item. There are no Lookup columns.
**Create every column with the internal name shown here** (no spaces). You can change display names afterwards. Internal names can't be renamed later.

### 3.1 MR_Projects
| Column | Type | Settings | Notes |
|---|---|---|---|
| Title | Single line (built in) | Required | Project name |
| HMWStatement | Multiple lines, plain text | | The assembled "How might we…" sentence |
| HMWAction | Single line | | Builder part 1 (C5) |
| HMWWho | Single line | | Builder part 2 (C5) |
| HMWOutcome | Single line | | Builder part 3 (C5) |
| Description | Multiple lines, plain text | | |
| Category | Choice | Personal, Professional, Unit. Default Personal | |
| Status | Choice | Draft, Active, On Hold, Completed, Archived. Default Draft | **Indexed** |
| CurrentPhase | Number | Min 1, max 5, 0 decimals, default 1 | C2 |
| MaxPhaseReached | Number | Min 1, max 5, default 1 | C3. **Indexed** |
| FocusIdeaID | Number | 0 decimals | C7 |
| LastActivity | Date and time | Date & time | **Indexed**. Every app write stamps it |
| ReturnVisitDate | Date and time | | C4. Written once |
| CompletedDate | Date and time | | Set when Status becomes Completed |
| WillingToShare | Yes/No | Default No | |
| ReferralInterest | Choice | None, Spark, Vision, Tesseract. Default None | |
| ReportCount | Number | Default 0 | C9 |
| LastReportDate | Date and time | | C9 |
| Created By (Author) | built in | **Indexed** | The owner. The home gallery filters on it |
| Created | built in | **Indexed** | Used by the digest and metrics |

### 3.2 MR_Ideas
| Column | Type | Settings | Notes |
|---|---|---|---|
| Title | Single line | Required | The idea itself (255 characters max) |
| ProjectID | Number | Required, 0 decimals, **Indexed** | |
| Description | Multiple lines, plain | | |
| Level | Number | 1 or 2, default 1 | 1 = brainstorm idea, 2 = Lotus petal |
| ParentIdeaID | Number | | Set on petals only: the ID of the centre idea |
| PetalPosition | Number | 1–8 | C7, petals only |
| ClusterName | Single line | | C6, Phase 1 |
| Selected | Yes/No | Default No | Phase 1 convergent pick |
| Impact | Number | 1–5, blank = unscored | Phase 2 |
| Feasibility | Number | 1–5, blank = unscored | **5 = easiest.** The app labels it "Ease" |
| SprintGroup | Single line | | C6, Phase 2 |

### 3.3 MR_Tasks
| Column | Type | Settings | Notes |
|---|---|---|---|
| Title | Single line | Required | |
| ProjectID | Number | Required, **Indexed** | |
| IdeaID | Number | | The petal (Level 2 idea) the task came from |
| DefinitionOfDone | Multiple lines, plain | **Required** | Enforced by both SharePoint and the app |
| Status | Choice | Backlog, To Do, Doing, Done. Default Backlog | |
| Sprint | Single line | | Defaults to the parent idea's SprintGroup |
| DueDate | Date only | | |
| CompletedDate | Date and time | | Set when moved to Done, cleared when moved out of Done |
| SortOrder | Number | | |

### 3.4 MR_CoachingRequests
| Column | Type | Settings | Notes |
|---|---|---|---|
| Title | Single line | Required | The app sets it to "Coaching – {ProjectTitle} – Phase {n}" |
| ProjectID | Number | Required, **Indexed** | |
| ProjectTitle | Single line | | C8 snapshot |
| Phase | Number | 1–5 | |
| Question | Multiple lines, plain | Required | |
| PreferredContact | Choice | Email, Teams, Either. Default Either | |
| Status | Choice | New, Assigned, Closed. Default New | **Indexed** |
| AssignedTo | Person or Group | People only, single | For the future coaching cadre. Blank means it's with the admin |
| ClosedDate | Date and time | | C8 |

The requester is the item's **Created By**, so there's no separate column for it.

### 3.5 MR_UserSettings (new, C1)
| Column | Type | Notes |
|---|---|---|
| Title | Single line | The user's email address (for display only. The app finds the row by Created By) |
| NoticeVersion | Number | The notice version the user acknowledged |
| NoticeAcknowledgedOn | Date and time | |

### 3.6 MR_Reports (library): see Q3
- **Option A (recommended):** no library. The report flow runs **as the participant** and saves the PDF in *their own* OneDrive under `/MissionReady/Reports/`. It's private by default, needs no permission tricks, and the flow can only ever read that user's own data. The admin sees usage through `ReportCount` and `LastReportDate`, but not the PDFs.
- **Option B:** MR_Reports library with **broken inheritance, Owners only**. The flow runs **as the admin**, checks that the caller owns the project, saves the PDF there, then uses the SharePoint action *Grant access to an item or a folder* (standard) to give the caller View access to that one file. This is more moving parts, and the flow has elevated rights, so it must check the caller's identity: it compares the project's Created By email with the caller's email, which the Power Apps (V2) trigger passes in the request header `x-ms-user-email`.

---

## 4. Permissions and privacy model

| Principal | Site | MR_Projects / Ideas / Tasks / CoachingRequests / UserSettings |
|---|---|---|
| Admin(s) | **Owners** (Full Control) | See and edit everything. Full Control includes *Override List Behaviors*, which bypasses item-level permissions |
| Participants | **Members**, using a custom permission level **"MR Contribute (no delete)"** (recommended, Q5) | Item-level settings: *Read: items created by the user*, *Create and Edit: items created by the user* |
| Future coaches | A custom level on **MR_CoachingRequests only** (see §6) | Read all coaching requests. No access to projects |

Key points:
- Item-level permission is a **list setting** (List settings → Advanced settings). It is enforced by SharePoint on every API call, including the Power Apps connector, the REST API, search and the "Export to Excel" button. The app is **not** what keeps data private, so even someone who opens the list directly in SharePoint only sees their own items.
- Because admins see everything, the app's "My Projects" gallery must **also** filter on `Created By`. Otherwise an admin's home screen would show every user's projects.
- Without a custom level, Contribute lets users **delete** their own items, which silently corrupts the metrics (a deleted project vanishes from "projects created"). I recommend a copy of Contribute without *Delete Items*, with an **Archive** action in the app instead. Deletion then becomes an admin task done on request. See Q5.
- **First-run notice:** a modal on first launch (and again whenever `NoticeVersion` goes up). It covers what is stored, who can see it (you, plus N named site owner roles), what is *not* done (no automatic contact, no grading), a "**Do not enter CUI, classified or PII**" warning, and how to ask for deletion. The acknowledgement is written to MR_UserSettings.

---

## 5. Licensing check

Every component must run on the Power Apps / Power Automate rights **included with M365 (G3/G5/E3/E5 in DoD)**. Nothing below is premium.

| Component | Connector / feature | Tier | OK? | Notes |
|---|---|---|---|---|
| Canvas app on SharePoint data | SharePoint | Standard | ✅ | |
| User profile and mail | Office 365 Users | Standard | ✅ | |
| Calling a flow from the app | Power Apps (V2) trigger, *Respond to a PowerApp or flow* | Standard / built in | ✅ | **Don't** use the *HTTP Response* action. It's in the premium "Request" connector. Use *Respond to a PowerApp or flow* |
| Coaching email | Office 365 Outlook – *Send an email (V2)* | Standard | ✅ | |
| Coaching Teams notice | Microsoft Teams – *Post message in a chat or channel* | Standard | ⚠️ Verify | Check the connector and the *Flow bot* poster exist in DoD (Tenant check T5) |
| Report HTML → PDF | OneDrive for Business – *Create file*, *Convert file* | Standard | ⚠️ Verify | Convert supports `.html` → PDF. Check it works in DoD (T4) |
| Saving the PDF | OneDrive (Option A) or SharePoint *Create file* + *Grant access to an item or a folder* (Option B) | Standard | ✅ | |
| Weekly digest | Recurrence, SharePoint *Get items*, Data Operations (*Select*, *Create HTML table*), Outlook | Built in / Standard | ✅ | |
| Word template population | — | **Premium** | ❌ Not used | Replaced by HTML → OneDrive Convert |
| Dataverse, solutions, environment variables, connection references | — | Needs Dataverse | ❌ Not used | Config values go in a *Compose* action at the top of each flow |
| *Send an HTTP request to SharePoint* | SharePoint | Standard | Not planned | It's **not** the premium HTTP connector, but I've designed around needing it. If a later phase needs it, I'll flag it |
| Power BI | — | Needs a Pro licence to share | Optional | The default is SharePoint views plus *Export to Excel*, which is free |

**Licensing verdict:** no feature in the locked scope needs a premium licence. The real risk isn't licensing but **DLP policy** (R-3) and **DoD connector availability** (T4, T5).

---

## 6. Coaching cadre (future), designed in now

- `AssignedTo` (Person) already exists. The flow treats blank as "admin" and filled as "that coach".
- **Visibility:** a coach who is a normal Member can't see other people's requests (item-level permissions). When coaches arrive:
  1. Create a permission level **"MR Coach"** by copying Read and adding *Override List Behaviors*.
  2. Break inheritance on **MR_CoachingRequests only** and grant the coaches group MR Coach (plus Edit if they should change Status).
  3. Coaches now see **all requests** (each carries its `ProjectTitle` snapshot and question) but **no projects**. If the participant wants to share more, they can use Phase 5 export or screen-share during the conversation. This keeps project data owner-only, which matches locked decision #2.
- Flow 1 gets an extra branch later ("When an item is modified" → Status = Assigned → notify AssignedTo). That's stubbed in Sprint 3.

---

## 7. Delegation review

**Rule for this app:** every query against a SharePoint list is a delegable `Filter` on an indexed column. Anything non-delegable runs on a **local collection scoped to one project**. Those collections are small by design, and I'll set a hard cap of **200 ideas and 300 tasks per project**, enforced in the app with a friendly message. That's far below the 2,000-row limit, so non-delegable functions on them are safe and give correct results.

| Where | Query | Delegable? | Notes |
|---|---|---|---|
| Home | `Filter(MR_Projects, 'Created By'.Email = gblMyEmail && Status.Value <> "Archived")` | ✅ | Person `.Email =` and Choice `.Value =/<>` both delegate on SharePoint. **See R-1 about which email to use** |
| Home | Sort by `LastActivity` descending | ✅ | `SortByColumns` on a single column |
| Home search | `StartsWith(Title, txtSearch.Text)` | ✅ | **Don't** use `Search()` (not delegable) or `in` (not delegable) |
| Home "Archived" toggle | `Status.Value = "Archived"` | ✅ | |
| Open project | `LookUp(MR_Projects, ID = varProjectID)` | ✅ | **Only `=` delegates on the `ID` column.** Never use `ID > x` |
| Load ideas | `ClearCollect(colIdeas, Filter(MR_Ideas, ProjectID = varProjectID))` | ✅ | One server call per project open |
| Load tasks | `ClearCollect(colTasks, Filter(MR_Tasks, ProjectID = varProjectID))` | ✅ | |
| PICK quadrants | `Filter(colIdeas, Level = 1 && Impact >= gblPickThreshold && Feasibility >= …)` | Local | Bounded collection |
| Lotus petals | `Filter(colIdeas, ParentIdeaID = varFocusID)` | Local | |
| WIP board columns and progress bar | `CountRows(Filter(colTasks, Status.Value = "Done"))` | Local | `CountRows` / `CountIf` **don't delegate** on SharePoint. Running them on the local collection is safe |
| Notice check | `LookUp(MR_UserSettings, 'Created By'.Email = gblMyEmail)` | ✅ | |
| Request coaching | `Patch(MR_CoachingRequests, Defaults(...), {...})` | n/a | Writes aren't subject to delegation |
| Admin metrics | — | — | **Not done in the app.** They use SharePoint views and the flows, which page over 5,000+ rows with pagination switched on |

Delegation traps I'll steer clear of throughout: `Search()`, `in`, `IsBlank()` inside a SharePoint `Filter`, `Lower()`/`Upper()`/`Len()` on columns, `CountRows`/`Sum` directly on a list, `ID` with anything but `=`, `AddColumns` before `Filter`, and filters on a Person column's `.DisplayName`. I'll flag every non-delegable formula inline in the `.fx` files with `// NON-DELEGABLE (local, bounded)`.

**The 5,000-item list view threshold** is a separate SharePoint limit. It's covered by indexing `ProjectID`, `Status`, `LastActivity`, `Created`, `Created By` and `MaxPhaseReached` **before** a list reaches 5,000 items. You can't add an index to a list that's already over the threshold through the UI, so create the indexes on day one.

---

## 8. App structure (detailed in Sprint 1)

```
scrSplash (notice check) → scrHome
scrHome → scrPhase1 Define & Generate
        → scrPhase2 Prioritize (PICK)
        → scrPhase3 Break Down (Lotus)
        → scrPhase4 Execute (WIP board)
        → scrPhase5 Outputs (Report, POAM stub)
Shared components: cmpHeader (phase stepper, Home, Request Coaching), cmpHelp (2–3 sentence refresher), cmpCoachingDialog, cmpNoticeDialog
```

- **Phase navigation is soft-gated:** the stepper suggests the next phase, but users can move freely, because this is a self-guided tool and not a compliance gate.
- **The write pattern:** every save goes through one formula pattern, `Patch` the item followed by `Patch` the project, setting `LastActivity = Now()`, `MaxPhaseReached = Max(existing, thisPhase)` and, if Status is Draft, `Status = "Active"`. That's 2 calls per save, which is acceptable.
- **Deep link:** `<app URL>?projectId=123` opens a project directly, and the coaching email uses it. Admins can open any project because they're owners.
- **Theme:** `App.Formulas` holds `gblColorPrimary`, `gblColorSurface`, `gblPickThreshold = 3`, `gblWipLimit = 3`, `gblNoticeVersion = 1` and similar values. If named formulas aren't switched on in your tenant (T3), the fallback is `Set()` in `App.OnStart`, and I'll ship both versions.
- **Controls:** classic controls inside horizontal and vertical containers. Modern (Fluent) controls arrive in gov clouds later and their YAML changes more often.

---

## 9. Risks and mitigations

| ID | Risk | Impact | Mitigation |
|---|---|---|---|
| R-1 | **Identity mismatch on DoD.** `User().Email` often returns the **UPN** (e.g. `1234567890.MIL@mil`), while `'Created By'.Email` holds the **mail** address (`first.last.mil@us.af.mil`). The home gallery would then show nothing | **High**: the app looks empty | Tenant check T2. Use `gblMyEmail = Office365Users.MyProfileV2().mail`, and set it from whichever value matches Created By in your tenant. Item-level permissions still protect the data either way |
| R-2 | Participants can't reach the SharePoint site | High: the app errors for every user | Q2: decide how participants get Member access |
| R-3 | **DLP policy** puts SharePoint, Outlook, OneDrive or Teams in different groups, or blocks Teams | High: flows are blocked at save | Check with the tenant Power Platform admin (T6) before Sprint 3 |
| R-4 | Flows are owned by a person who PCSes or separates, and break | Medium | Add a **co-owner** (a second admin) to every flow and the app. Handover checklist in the admin guide. A non-person account is better if your tenant allows one |
| R-5 | Users enter CUI, PII or classified content | High (compliance) | Notice text, a placeholder hint on every text box, a site sensitivity label if available, and admin reviews only at aggregate level |
| R-6 | **Privacy Act.** The data is about named personnel and retrieved by name | Medium | **Have your unit Privacy Act / PII monitor review the notice text and data model before launch.** I'll draft the notice to read as a PA-style statement, but I can't tell you whether a SORN applies |
| R-7 | Paste-YAML isn't available, or the schema has changed | Medium | Every screen ships with a control and property table fallback. Tenant check T3 |
| R-8 | OneDrive *Convert file* is missing or poor quality in DoD | Medium: affects Phase 5 only | Tenant check T4. Fallback: deliver the `.html` file (it opens in any browser and prints to PDF) |
| R-9 | Unique-permission sprawl (Option B only) | Low | One unique scope per report. The SharePoint guidance limit is about 50,000 per list, so this is fine at PDC scale |
| R-10 | The environment has Dataverse and Studio quietly creates the app inside a solution | Low | That's storage, not licensing, so it does **not** trigger premium. Fine either way. Just don't use environment variables or connection references |
| R-11 | Users delete items in SharePoint and the metrics drift | Medium | Q5: a no-delete permission level |
| R-12 | Teams tab or mobile: Power Apps mobile or Teams side-loading is restricted on government devices | Low | The primary entry is the browser link. Add as a Teams **Website** tab if the Power Apps Teams app is blocked |
| R-13 | Time zones: "different day" for repeat engagement | Low | Measure in the user's **local** day inside the app: `DateValue(Now())` vs the local value of `Created` |
| R-14 | Accessibility (Section 508) | Medium | Every control gets an `AccessibleLabel`, theme contrast is at least 4.5:1, and nothing relies on colour alone (PICK quadrants carry text labels) |

---

## 10. Tenant checks: please run these before Sprint 1 (about 45 minutes)

I can't see your tenant, so these checks replace guesses with facts. Reply with the results.

| # | Check | How | Tell me |
|---|---|---|---|
| T1 | **Environment and maker rights** | In the Power Apps maker portal for your cloud, note the environment picker (top right). Can you create a blank canvas app? | Environment name (default or a named one), and whether it shows Dataverse tables |
| T2 | **Identity values** | Blank canvas app → add the **Office 365 Users** data source → a Label with `User().Email & " / " & Office365Users.MyProfileV2().mail & " / " & Office365Users.MyProfileV2().userPrincipalName`. Then create any item in any SharePoint list and look at Created By → hover → email | Which of the 3 values matches the Created By email **exactly**. (You can redact the digits.) |
| T3 | **Named formulas and YAML paste** | In Studio: Settings → Updates → search "Named formulas". Then select any control, right-click → **Copy**, and paste into Notepad | Is "Named formulas" there and on? Does the paste produce YAML starting with `- ControlName:` or similar? |
| T4 | **HTML → PDF** | New instant flow (manual trigger) → OneDrive *Create file* `test.html` with content `<h1>Test</h1><table border=1><tr><td>A</td></tr></table>` → OneDrive *Convert file* (Id from the previous step, Target type PDF) → OneDrive *Create file* `test.pdf` with the File content from Convert. Run it | Did the PDF render the heading and table? |
| T5 | **Teams** | In the same test flow, add Microsoft Teams → *Post message in a chat or channel* → Post as **Flow bot** → Post in **Chat with Flow bot** → Recipient = you | Is the action available? Did the message arrive? |
| T6 | **DLP** | Ask your Power Platform admin, or check the admin center if you have access: which DLP policy covers your environment, and are SharePoint, Office 365 Outlook, Office 365 Users, OneDrive for Business and Microsoft Teams all in the **same** group (Business)? | Yes, no, or unknown |

---

## 11. Questions for you (answers needed before Sprint 1)

**Q1 – Environment.** Will you build in the **default** environment or a dedicated one? A dedicated environment (if your admins allow it) keeps this away from tenant-wide DLP changes. Either works for the design.

**Q2 – Site access for participants.** The app only works if every participant is a site Member. Options:
- **(a)** Add *Everyone except external users* to Members, with the no-delete level. This scales with zero admin effort, but many DoD tenants disable it.
- **(b)** An M365 or security group that you add people to. This gives you a roster but adds friction to "self-guided".
- **(c)** Site access requests turned on, with you approving each one. Most friction.

  I recommend **(a)** if your tenant allows it, otherwise **(b)**.

**Q3 – Report storage.** **Option A** (the user's own OneDrive, flow runs as the user. Recommended: simplest and most private) or **Option B** (MR_Reports library, flow runs as the admin, with per-file grants)? Choose B only if the admin genuinely needs to read participants' PDFs.

**Q4 – Admin notifications.** Should notifications go to **one person**, a **distribution list or shared mailbox**, or a **Teams channel** (the admin team's)? Is there a second admin I should design in as co-owner?

**Q5 – Deletion.** Agree with the custom **"MR Contribute (no delete)"** level plus in-app Archive, with deletion only on request to the admin?

**Q6 – Repeat engagement definition (not blocking, I'll use the default).** The default is: *the owner **opens** the project in the app on a different local calendar day within 14 days of its creation.* The stricter alternative is *makes a change* on a different day. Opening is a better measure of "came back to it", but if you'd prefer the stricter version, say so.

---

## 12. Sprint plan (unchanged from your brief)

| Sprint | Deliverables |
|---|---|
| **0** | This document ← *you are here* |
| 1 | `01-sharepoint-build.md`, `02-powerapps-build.md`, App.Formulas, the save pattern, Splash/Notice, Home, Phase 1 (YAML and tables) |
| 2 | Phase 2 (sliders, PICK 2×2, sprint groups), Phase 3 (Lotus, petal → task with required DoD) |
| 3 | Phase 4 (WIP board and progress), Flow 1 (coaching), Flow 2 (digest) |
| 4 | Flow 3 (report), Phase 5, test plan, admin guide (metrics), user quickstart |
| 5 | Optional single-file HTML prototype (localStorage) |
