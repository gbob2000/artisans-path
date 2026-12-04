// =====================================================================
// Mission Ready – App.OnStart
// Where: Tree view > App > property dropdown "OnStart" > paste.
// After pasting: App > "..." > Run OnStart.
// Keep App.StartScreen = scrHome.
// =====================================================================

// 1. Who am I? Must match the email SharePoint stores in "Created By".
//    Tenant check T2: if Created By matches User().Email and NOT the profile mail,
//    swap the order inside Coalesce().
Set(gblMyEmail,
    Coalesce(
        IfError(Office365Users.MyProfileV2().mail, Blank()),
        User().Email
    )
);

// 2. Am I an admin? (MR_Admins: participants can read it, so this is just "not found" for them.)
//    Delegable: Title = text.
Set(gblIsAdmin, IfError(!IsBlank(LookUp(MR_Admins, Title = gblMyEmail)), false));

// 3. Have I acknowledged the current notice?  Delegable: Person .Email =
Set(gblSettings, LookUp(MR_UserSettings, 'Created By'.Email = gblMyEmail));
Set(gblShowNotice,
    IsBlank(gblSettings) || Coalesce(gblSettings.NoticeVersion, 0) < gblNoticeVersion
);

// 4. Home view and deep link  (app link + "?projectId=123" opens that project)
Set(gblHomeScope, "Mine");
Set(gblStartProjectID, Coalesce(IfError(Value(Param("projectId")), 0), 0));

// 5. Empty project context
Set(gblProjectID, 0);
Set(gblIsOwner, false);
Set(gblCoachPhase, 1);
