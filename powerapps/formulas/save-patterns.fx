// =====================================================================
// Mission Ready – save patterns (reference). The screens already contain
// these. Use this file when you add a new write anywhere.
// =====================================================================

// ---------- Pattern 1: CREATE (with error handling) ----------
// IfError turns a failed Patch into Blank(), so we never Set a variable to an error.
With(
    {r: IfError(
            Patch(MR_Ideas, Defaults(MR_Ideas),
                  {Title: "…", ProjectID: gblProjectID, Level: 1, Selected: false}),
            Blank())},
    If(IsBlank(r),
        Notify("Couldn't save. Check your connection and try again.", NotificationType.Error),
        Collect(colIdeas, r);          // keep the local collection in step
        Select(btnP1Touch)             // stamp the project (Pattern 3)
    )
);

// ---------- Pattern 2: UPDATE one item from a gallery row ----------
// LookUp by ID is delegable and gives Patch a real SharePoint record.
With(
    {r: IfError(
            Patch(MR_Ideas, LookUp(MR_Ideas, ID = ThisItem.ID), {Selected: true}),
            Blank())},
    If(IsBlank(r),
        Notify("Couldn't save. Check your connection and try again.", NotificationType.Error),
        Patch(colIdeas, ThisItem, {Selected: r.Selected});
        Select(btnP1Touch)
    )
);

// ---------- Pattern 3: TOUCH the project (hidden button btnP<n>Touch, one per phase screen) ----------
// Every write calls Select(btnP<n>Touch). Only the OWNER's activity counts, so an admin
// looking at someone else's project never changes their metrics.
// Change the two 1s to the screen's phase number on each phase screen.
If(gblIsOwner,
    With(
        {r: IfError(
                Patch(MR_Projects, gblProject, {
                    LastActivity:    Now(),
                    CurrentPhase:    1,
                    MaxPhaseReached: Max(Coalesce(gblProject.MaxPhaseReached, 1), 1),
                    Status:          {Value: If(gblProject.Status.Value = "Draft", "Active", gblProject.Status.Value)}
                }),
                Blank())},
        If(!IsBlank(r), Set(gblProject, r))
    )
);

// ---------- Pattern 4: DELETE (Ideas and Tasks only. Projects are archived, never deleted) ----------
// IfError(value, onError, onSuccess): the 3rd argument runs only if there was no error.
IfError(
    Remove(MR_Ideas, LookUp(MR_Ideas, ID = ThisItem.ID)),
    Notify("Couldn't remove it. Check your connection and try again.", NotificationType.Error),
    Remove(colIdeas, ThisItem);
    Select(btnP1Touch)
);

// ---------- Pattern 5: OPEN a project (btnHmOpenProject on scrHome) ----------
// Loads the project once, then caches its ideas and tasks in collections.
// The ClearCollect filters are DELEGABLE (Number =). Everything after runs on
// the local, bounded collections.
