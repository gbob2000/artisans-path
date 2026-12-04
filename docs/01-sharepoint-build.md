# 01 – SharePoint build guide (click-by-click)

**Time:** about 90 minutes. **You need:** Owner of your Team. **Do these parts in order.**

> Menu names are from SharePoint Online as of late 2026. If a label is slightly different on your screen, look for the closest match. The steps are the same.
> Don't put real participant data in the lists until the test steps in Part J pass.

---

## Part A – Find your Team's SharePoint site

1. In Teams, open your Team and go to any **standard** channel (for example **General**). Don't use one of your private channels.
2. Select the **Files** tab, then **Open in SharePoint**. (It may be under the **…** menu.)
3. Your browser opens the channel's folder. Click the **site name** (top left) to go to the site home page.
4. Copy the address up to and including the site name, for example
   `https://<yourtenant>.sharepoint-mil.us/sites/<YourTeam>`
   **Save this somewhere. You'll need it as the site URL in Power Apps and the flows.**

> Your private channels each have their own separate site, and nothing below touches them.

---

## Part B – Create the admin channel

1. In Teams, go to your Team → **…** next to the Team name → **Add channel**.
2. Name: `Mission Ready Admin`. Description: `Mission Ready admin view and coaching notices`.
3. Channel type (privacy): **Standard**. This is important: a private channel would create a separate site.
4. Select **Create**. You'll add the app as a tab in the Power Apps guide, step 13.

---

## Part C – Create the "MR Contribute (no delete)" permission level

1. On the site home page: **Settings (gear)** → **Site permissions** → **Advanced permissions settings**.
2. On the ribbon, select **Permission Levels**.
3. Select the **Contribute** link (the name, not the checkbox).
4. Scroll to the bottom → **Copy Permission Level**.
5. Name: `MR Contribute (no delete)`
   Description: `Contribute without delete. Used by Mission Ready lists.`
6. Under **List Permissions**, **untick**:
   - **Delete Items**
   - **Delete Versions**
7. Leave everything else as it is → **Create**.

---

## Part D – Create the "MR Participants" SharePoint group

1. Still in **Advanced permissions settings** → ribbon → **Create Group**.
2. Fill in:
   - Name: `MR Participants`
   - About me: `People who use the Mission Ready app`
   - Group owner: **you**
   - Who can view the membership of the group?: **Group Members**
   - Who can edit the membership of the group?: **Group Owner**
   - Allow requests to join/leave this group?: **No**
   - **Give group permission to this site: untick everything.** Participants get permission on the lists only (Part H).
3. Select **Create**. The group page opens.
4. **New** → **Add Users** → in the box type `Everyone except external users`.
   - **If it appears:** select it. Everyone in your tenant can now use the app (item-level permissions keep their data private).
   - **If it doesn't appear:** your tenant has turned it off. Add people by name instead (start with yourself and one colleague who will help you test). You'll add each PDC class here later. See the admin guide (Sprint 4).
5. Select **Show options** → **untick "Send an email invitation"** → **Share**.

---

## Part E – Create the 6 lists

### How to create one list

1. Go to the site home → **+ New** → **List** → **Blank list**.
2. Name: exactly as shown below (e.g. `MR_Projects`, with no spaces). Description: as shown.
3. **Untick "Show in site navigation".**
4. **Create**.

### How to add one column

1. In the list, select **+ Add column** (the far right of the column headers).
2. Choose the type (the mapping is below) → **Next**.
3. **Name**: type the name **exactly as shown**. This becomes the permanent internal name. No spaces, and check the spelling before saving: it can't be changed later.
4. Open **More options** for the settings shown in the table (Required, Min/Max, Default…).
5. **Save**.

| Type in the tables below | Choose in SharePoint | More options to set |
|---|---|---|
| Text | **Text** | Required if shown |
| Note | **Multiple lines of text** | **Turn OFF "Use enhanced rich text"** (plain text), Required if shown |
| Number | **Number** | Decimal places **0**, Min, Max, Default, Required as shown |
| Choice | **Choice** | Type each choice on its own line, set the **Default value**, and **turn OFF "Can add values manually"** |
| DateTime | **Date and time** | Include time: **Yes** |
| Date | **Date and time** | Include time: **No** |
| Yes/No | **Yes/No** | Default value as shown |
| Person | **Person** | Allow multiple selections **No**, Allow selection of groups **No** |

**The Title column already exists in every list.** Leave it, as it's already required.

### List 1 – `MR_Projects`
Description: `Mission Ready projects (one per participant project)`

| Name | Type | Settings |
|---|---|---|
| HMWStatement | Note | |
| HMWAction | Text | |
| HMWWho | Text | |
| HMWOutcome | Text | |
| Description | Note | |
| Category | Choice | Personal / Professional / Unit. Default **Personal** |
| Status | Choice | Draft / Active / On Hold / Completed / Archived. Default **Draft** |
| CurrentPhase | Number | Min 1, Max 5, Default 1 |
| MaxPhaseReached | Number | Min 1, Max 5, Default 1 |
| FocusIdeaID | Number | |
| LastActivity | DateTime | |
| ReturnVisitDate | DateTime | |
| CompletedDate | DateTime | |
| WillingToShare | Yes/No | Default **No** |
| ReferralInterest | Choice | None / Spark / Vision / Tesseract. Default **None** |
| ReportCount | Number | Min 0, Default 0 |
| LastReportDate | DateTime | |

> Choice values must be typed **exactly** as shown, including capitals and the space in "On Hold". The app compares them as text.

### List 2 – `MR_Ideas`
Description: `Ideas and Lotus petals for each project`

| Name | Type | Settings |
|---|---|---|
| ProjectID | Number | **Required**, Min 1 |
| Description | Note | |
| Level | Number | Min 1, Max 2, Default 1 |
| ParentIdeaID | Number | |
| PetalPosition | Number | Min 1, Max 8 |
| ClusterName | Text | |
| Selected | Yes/No | Default **No** |
| Impact | Number | Min 1, Max 5 (**no default**: blank means "not scored yet") |
| Feasibility | Number | Min 1, Max 5 (**no default**) |
| SprintGroup | Text | |

### List 3 – `MR_Tasks`
Description: `Backlog and WIP-board tasks`

| Name | Type | Settings |
|---|---|---|
| ProjectID | Number | **Required**, Min 1 |
| IdeaID | Number | |
| DefinitionOfDone | Note | **Required** |
| Status | Choice | Backlog / To Do / Doing / Done. Default **Backlog** |
| Sprint | Text | |
| DueDate | Date | |
| CompletedDate | DateTime | |
| SortOrder | Number | |

### List 4 – `MR_CoachingRequests`
Description: `Opt-in coaching requests`

| Name | Type | Settings |
|---|---|---|
| ProjectID | Number | **Required**, Min 1 |
| ProjectTitle | Text | |
| Phase | Number | Min 1, Max 5 |
| Question | Note | **Required** |
| PreferredContact | Choice | Email / Teams / Either. Default **Either** |
| Status | Choice | New / Assigned / Closed. Default **New** |
| AssignedTo | Person | |
| ClosedDate | DateTime | |

### List 5 – `MR_UserSettings`
Description: `One row per user: notice acknowledgement`

| Name | Type | Settings |
|---|---|---|
| NoticeVersion | Number | Min 0 |
| NoticeAcknowledgedOn | DateTime | |

### List 6 – `MR_Admins`
Description: `Mission Ready program administrators (shows the All projects view)`

| Name | Type | Settings |
|---|---|---|
| Admin | Person | |

**Check:** open each list → **Settings (gear)** → **List settings** → scroll to **Columns** and compare against the tables. Spelling of the names matters, and so do the choice values.

---

## Part F – Indexes (do this now, while the lists are empty)

For each list: **Settings (gear)** → **List settings** → scroll to the bottom of the **Columns** section → **Indexed columns** → **Create a new index** → choose the **Primary column** → **Create**. Repeat for each column below.

| List | Columns to index |
|---|---|
| MR_Projects | Status, LastActivity, MaxPhaseReached, Created, Created By |
| MR_Ideas | ProjectID |
| MR_Tasks | ProjectID, Status |
| MR_CoachingRequests | ProjectID, Status |
| MR_UserSettings | Created By |
| MR_Admins | Title |

> Why now: once a list passes 5,000 items, SharePoint won't let you add an index through the UI, and unindexed filters start failing. Indexing an empty list takes seconds.

---

## Part G – Privacy settings on each list (item-level permissions)

Do this for **MR_Projects, MR_Ideas, MR_Tasks, MR_CoachingRequests and MR_UserSettings** (not MR_Admins):

1. **Settings (gear)** → **List settings** → **Advanced settings**.
2. **Item-level Permissions**:
   - Read access: **Read items that were created by the user**
   - Create and Edit access: **Create items and edit items that were created by the user**
3. **Attachments**: **Disabled** (confirm the warning). This stops files, which might contain CUI, being uploaded through SharePoint.
4. **Folders** (Make "New Folder" command available?): **No**.
5. **Search** (Allow items from this list to appear in search results?): **No**.
6. **OK**.

For **MR_Admins**, set only steps 3–6 (Attachments Disabled, Folders No, Search No).

---

## Part H – Give the lists their own permissions

Do this for **all 6 lists**:

1. **Settings (gear)** → **List settings** → **Permissions for this list**.
2. Ribbon → **Stop Inheriting Permissions** → **OK**.
3. Tick **`<Your Team> Members`** and **`<Your Team> Visitors`** → ribbon → **Remove User Permissions** → **OK**.
   - **Keep `<Your Team> Owners`** (Full Control). That's you and your co-owners: the admins.
4. Ribbon → **Grant Permissions** → type `MR Participants` → **Show options** → **untick "Send an email invitation"** → choose the level from the table → **Share**.

| List | MR Participants level |
|---|---|
| MR_Projects | **MR Contribute (no delete)** |
| MR_Ideas | **Contribute** (deleting brainstorm ideas is part of the technique) |
| MR_Tasks | **Contribute** |
| MR_CoachingRequests | **MR Contribute (no delete)** |
| MR_UserSettings | **MR Contribute (no delete)** |
| MR_Admins | **Read** |

5. The list's permission page should now show **only** `<Your Team> Owners` (Full Control) and `MR Participants` (your chosen level). Ignore any "Limited Access" entries: SharePoint adds those itself.

> ⚠️ Never click **Delete unique permissions** on these lists. That would hand them back to your whole Team. The admin guide includes a monthly 2-minute check for this.

> **Reminder:** every **Owner** of your Team can see all participant data. Keep your owner list short (see the architecture doc, §4.2).

---

## Part I – Register yourself as an admin

1. Open **MR_Admins** → **+ New**.
2. **Title**: your email address in the **exact format that matched "Created By"** in tenant check T2 (usually your profile mail address, for example `first.last.mil@us.af.mil`).
3. **Admin**: pick yourself.
4. **Save**. Add a row for each co-admin the same way.

---

## Part J – Check it works (before building the app)

**Check 1 – Permissions (2 minutes, just you):**
On any MR list → **List settings** → **Permissions for this list** → ribbon → **Check Permissions** → enter a colleague's name:

- If they're in MR Participants, it should say **MR Contribute (no delete)** (or Contribute) **"Given through the MR Participants group"**.
- For a Team Member **not** in MR Participants, it should say **None** (Limited Access at most).

**Check 2 – Privacy (5 minutes, with one helper colleague in MR Participants):**

1. **You** add one item to MR_Projects with Title `TEST – owner`.
2. **Your colleague** opens the MR_Projects list address (send them the link from your browser). They should see an **empty list**, not your item.
3. **They** add an item `TEST – helper` and save it.
4. **You** refresh the list. You see **both** items, because you're an Owner.
5. **They** try to delete their item. On MR_Projects the **Delete** option should be missing or fail.
6. Delete both test items (you can, as an Owner).

If any step behaves differently, **stop and tell me what you saw** before building the app.

---

## Done – what you have now

- 6 lists with indexed columns, item-level privacy, their own permissions and no attachments
- The "MR Participants" group and the "MR Contribute (no delete)" level
- A "Mission Ready Admin" standard channel, ready for the app tab
- Your site URL saved

**Next:** `02-powerapps-build.md`.
