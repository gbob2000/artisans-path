# 02 – Power Apps build guide (Sprint 1: setup, Home, Phase 1, Coaching)

**Time:** about 2 hours. **Before you start:** finish `01-sharepoint-build.md` (including the Part J checks), and have your **site URL** handy.

## How to read this guide

- **Code boxes** contain text to paste. In Studio, paste it into the **formula bar** (for a property) or onto a **screen in Tree view** (for YAML).
- **Copying from Word:** paste into **Notepad first**, then copy again from Notepad into Studio. That strips Word formatting. Check that quotes stay straight (`"`), not curly (`“ ”`).
- **Indentation matters in YAML.** Copy whole lines and don't re-indent anything.
- **Long lines wrap on the page in Word.** That's only how they're displayed: when you copy, each one is still a single line. Don't add line breaks.
- Each section ends with a **✅ Check** so you know it worked before moving on.

---

## Step 1 – Create the app

1. Open the **Power Apps maker portal** for your cloud (the one you used for tenant checks T1–T3), and confirm the **environment** (top right) is the one you chose.
2. **+ Create** → **Blank app** → **Blank canvas app**.
3. App name: `Mission Ready`. Format: **Tablet** → **Create**.
4. If a welcome dialog appears, select **Skip**.

✅ Studio opens with **Screen1**.

## Step 2 – App settings

1. **Settings** (gear, top bar) → **Display**:
   - **Scale to fit: Off**
   - **Lock aspect ratio: Off**
   - **Lock orientation: Off**
   (This is what makes the layout fit phones as well as desktops.)
2. **Settings → General**: **Data row limit** = `2000`.
3. **Settings → Updates**. Look in the **New**, **Preview** and **Experimental** tabs:
   - **Named formulas**: **On** (if it's listed and off)
   - **Formula-level error management**: **On** (if it's listed and off. Many tenants no longer show it because it's always on)
   - Leave everything else as it is.
4. Close Settings. If Studio asks you to save and reload, **save as `Mission Ready`** and reopen.

✅ Settings → Display shows Scale to fit Off.

## Step 3 – Add data sources

1. Left bar → **Data** (cylinder icon) → **+ Add data** → search **SharePoint** → select it.
2. Choose your existing connection (or **Connect directly (cloud services)** → **Connect**).
3. Paste your **site URL** → **Connect**.
4. Tick: **MR_Admins, MR_CoachingRequests, MR_Ideas, MR_Projects, MR_Tasks, MR_UserSettings** → **Connect**.
5. **+ Add data** again → search **Office 365 Users** → add it.

✅ The Data pane lists 6 MR_ lists plus **Office365Users**, spelled exactly like that.

## Step 4 – App.Formulas, OnStart and StartScreen

1. Tree view → select **App**.
2. Property dropdown (top left) → **Formulas** → paste the whole of **App.Formulas** (code below).
   - *If **Formulas** isn't in the dropdown,* named formulas aren't available in your tenant. Use **App.Formulas.FALLBACK** instead: paste it at the top of **OnStart** (it's in the repo at `powerapps/formulas/`, and in the appendix of the Word file).
3. Property dropdown → **OnStart** → paste **App.OnStart**.
4. Property dropdown → **StartScreen** → type `scrHome`. Ignore the red error until step 5.
5. Tree view → **App** → **…** → **Run OnStart**.

✅ No red underline in Formulas or OnStart. (A red underline on `scrHome` in StartScreen is expected until step 5.)

> **Tenant check T2 reminder:** OnStart uses your **profile mail** to match "Created By". If T2 showed that **`User().Email`** matched Created By and the profile mail **didn't**, swap the two lines inside `Coalesce(...)` in OnStart.

## Step 5 – Create the screens

1. Tree view → rename **Screen1** to `scrHome` (double-click the name).
2. **+ New screen** → **Blank**, six times. Rename them:
   `scrPhase1`, `scrPhase2`, `scrPhase3`, `scrPhase4`, `scrPhase5`, `scrCoaching`
3. Select **every** screen and set its **Fill** property to `gblColorBg`.

✅ 7 screens in Tree view, with scrHome at the top. StartScreen's error is gone.

## Step 6 – Check the control versions (10 minutes, prevents most paste failures)
The YAML names each control with a version (for example `Classic/Button@2.2.0`). Studio in your tenant may use different numbers. Check them once:

1. On **scrPhase5** (a placeholder for now), insert one of each control below. When modern controls are turned on, the classic ones are listed under a **Classic** heading in the Insert pane.

| Insert this | Its line in my YAML |
|---|---|
| Layout → **Vertical container** | `Control: GroupContainer@1.3.0` with `Variant: AutoLayout` |
| Layout → **Container** | `Control: GroupContainer@1.3.0` with `Variant: ManualLayout` |
| **Text label** (classic) | `Control: Label@2.5.1` |
| **Button** (classic) | `Control: Classic/Button@2.2.0` |
| **Text input** (classic) | `Control: Classic/TextInput@2.3.2` |
| **Checkbox** (classic) | `Control: Classic/CheckBox@2.1.0` |
| **Drop down** (classic) | `Control: Classic/DropDown@2.3.1` |
| **Vertical gallery**, then choose the **Blank** layout | `Control: Gallery@2.15.0` with `Variant: Vertical` |

2. For each one: select it in Tree view → **Ctrl+C** → paste into **Notepad**. Look for the `Control:` line, and the `Variant:` line for the container and the gallery.
3. **If any line differs** from my YAML: in Notepad, open my screen file → **Edit → Replace** → replace my version with yours → **Replace All**. Do this for each of the screen files.
4. Delete the test controls from scrPhase5.

> **If Ctrl+C → Notepad pastes nothing useful** (no `Control:` lines), YAML paste isn't available in your tenant. Use the **manual build** lists in the appendix instead of steps 7–8.

## Step 7 – Paste the screens (in this order)
Paste the screens in this order. Earlier screens are referred to by later ones, so pasting out of order shows red errors until the rest arrive.

| Order | File | Paste onto |
|---|---|---|
| 1 | `scrPhase2.PLACEHOLDER.pa.yaml` | scrPhase2 |
| 2 | `scrPhase3.PLACEHOLDER.pa.yaml` | scrPhase3 |
| 3 | `scrPhase4.PLACEHOLDER.pa.yaml` | scrPhase4 |
| 4 | `scrPhase5.PLACEHOLDER.pa.yaml` | scrPhase5 |
| 5 | `scrCoaching.pa.yaml` | scrCoaching |
| 6 | `scrPhase1.pa.yaml` | scrPhase1 |
| 7 | `scrHome.pa.yaml` | scrHome |

For each one:

1. Open the file in Notepad → select **from the first line that starts with `- `** (for example `- conHmMain:`) **to the end** → **Ctrl+C**.
2. In Studio Tree view, **select the screen** (click its name) → **Ctrl+V**.
3. The controls appear inside the screen. **If you get an error instead**, read the message:
   - *"…version…"* or *"unknown control"* → recheck step 6 for that control.
   - *"…property…"* → delete that one property line from the YAML and paste again. Then set that property by hand afterwards, using the appendix.
   - Anything else → use the manual build for that screen, and send me the exact message.

✅ Each screen shows its controls, and the Tree view shows the control names from the file (conHmMain, galHmProjects, …). **If Studio renamed something** (for example `btnP1Touch_1`), a control with that name already exists. Delete the duplicate and rename the new one back, because formulas refer to these names.

## Step 8 – Screen properties set by hand
| Screen | Property | Value |
|---|---|---|
| all 7 | Fill | `gblColorBg` (done in step 5) |
| scrHome | OnVisible | see the box below |

**scrHome.OnVisible** (opens a project straight from a link such as `…?projectId=12`):
```
If(gblStartProjectID > 0,
    Set(gblOpenID, gblStartProjectID);
    Set(gblStartProjectID, 0);
    Select(btnHmOpenProject)
)
```

## Step 9 – Check for errors and delegation warnings

1. Top bar → **App checker** (stethoscope icon).
2. **Formulas:** there should be **0 errors**. If there are any, the checker names the control. Compare its formula with the appendix.
3. **Performance / delegation:** there should be **no delegation warnings** (yellow triangles) on **galHmProjects**. All other galleries use local collections by design, so they don't produce delegation warnings.
   - If you see a delegation warning on galHmProjects, tell me the exact text. Don't build on top of it.

## Step 10 – Test it (in Studio, press **F5** or the ▶ Play button)
| # | Do this | Expect |
|---|---|---|
| 1 | Start the app (App → Run OnStart, then Play on scrHome) | The "Before you start" notice appears |
| 2 | **I understand** | The notice closes. MR_UserSettings has 1 item with your email |
| 3 | Run OnStart again, then Play | The notice does **not** appear again |
| 4 | **+ New project** → leave the name empty → **Create** | A warning: "Give your project a name." |
| 5 | Name `TEST Alpha`, Category Professional → **Create** | Opens **Phase 1**. The project is in MR_Projects with Status Draft |
| 6 | Add 4 ideas | They appear newest first. The count goes up. MR_Ideas has 4 items with the right ProjectID. MR_Projects Status changes to **Active** and LastActivity updates |
| 7 | **Remove** one idea | It disappears from the app and from MR_Ideas |
| 8 | Tab **b. Cluster & select** → type cluster names on 2 ideas (press Tab to leave each box) → tick 2 ideas | The list regroups by cluster. The selected count shows 2. MR_Ideas shows ClusterName and Selected |
| 9 | Tab **c. How Might We** → fill in 2 blanks → **Save statement** | A warning that all three are needed |
| 10 | Fill in all 3 → **Save statement** | A green "saved" message. MR_Projects HMWStatement holds the full sentence |
| 11 | **Technique tips ▾** | A 2–3 sentence refresher appears |
| 12 | **Request coaching** → empty → **Send request** | A warning |
| 13 | Type a question → **Send request** | A green message, and you're back on Phase 1. MR_CoachingRequests has 1 item with ProjectTitle and Phase 1 |
| 14 | **‹ Home** | TEST Alpha is listed with "Phase 1 of 5 (Define)" and today's date |
| 15 | Search box: type `TES` | TEST Alpha stays. Type `XYZ` and it disappears |
| 16 | **Archive** | The project disappears. Tick **Archived** and it appears with **Reactivate** |
| 17 | **Reactivate**, then untick Archived | It's back in the list |
| 18 | (Admin) **All projects** | You see every participant's projects with owner names. Opening one shows the yellow **read-only** banner, and the inputs are greyed out |
| 19 | Stepper **2 · Prioritize** | The placeholder "coming in Sprint 2" screen, with **‹ Back** working |

**Privacy test (with your helper colleague) after publishing (step 11):** they create a project. You, in **My projects**, don't see it. In **All projects** you do. They never see yours.

## Step 11 – Save, publish and share

1. **File → Save**, then **Publish → Publish this version**.
2. Go back to the maker portal → **Apps** → **…** next to Mission Ready → **Share**.
3. Add who can use the app:
   - **Everyone in your organization**, if that option exists and your policy allows it, **or**
   - Your helper colleague now, and later each PDC class (paste their email addresses, separated by semicolons).
   - **Don't** tick "Co-owner" for participants.
4. Studio may warn that the app uses SharePoint and the users need access to the data. **That's already handled** by the MR Participants group. Just remember the rule: **anyone you share the app with must also be in MR Participants**, otherwise they'll get "access denied" errors.
5. **Co-owner:** add your second admin as **Co-owner**, so the app survives if you PCS.

## Step 12 – Get the link
Maker portal → **Apps** → **…** → **Details** → copy the **Web link**. This is the link you give participants.
To open a specific project directly, add `&projectId=<ID>` to the end of the link (the coaching email will do this automatically in Sprint 3).

## Step 13 – Add the app to your "Mission Ready Admin" channel

1. In Teams → **Mission Ready Admin** channel → **+** (Add a tab).
2. Search **Power Apps** → choose **Mission Ready** → **Save**.
3. **If Power Apps isn't offered** (some tenants block it), choose **Website** instead → name `Mission Ready` → paste the **Web link** → **Save**.

✅ The tab opens the app, and as an admin you see the My projects / All projects switch.

---

# Appendix A – Formulas to paste

### App.Formulas
```
{{APP_FORMULAS}}
```

### App.OnStart
```
{{APP_ONSTART}}
```

### App.Formulas.FALLBACK (only if named formulas aren't available)
```
{{APP_FALLBACK}}
```

### Save patterns (reference for later changes)
```
{{SAVE_PATTERNS}}
```

# Appendix B – Screen YAML (paste in step 7)
{{YAML}}

# Appendix C – Manual build (use if YAML paste fails)
How to use these lists:

- Add each control **in the order listed**, inside the container named. The order inside a container is the order on screen.
- Rename it to the **name in the heading**. Formulas depend on these exact names.
- Set every property listed: select the property in the dropdown, then paste the value into the formula bar **without the leading `=`**.
- Leave any property that isn't listed at its default value.
- For containers, set **LayoutDirection** first: Vertical container = Vertical, Horizontal container = Horizontal.

{{TABLES}}
