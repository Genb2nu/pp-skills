// App.Formulas starter. Paste into App > Formulas.
// Replace {{APP}}, {{ORG}}, {{PREFIX}}, {{PUBLISHER}}, then work through every `// TODO:`.
// Keep the //-----Banner-----// sections and their order.
// This file is a menu, not a set to copy whole: keep only what this app uses and add entries as features need them.
// Entries marked "Feature:" are examples; delete each one that no feature in this app uses.
// Before pasting, check the dependencies exist (app-formulas.md, "Check the dependencies first").

//-----Configs-----//
// Developer constants: text, formats, timeouts, layout numbers. Business settings go in fxConfig.
fxAppDefaults = {
    App: {
        Name: "{{APP}}",
        Logo: "",                   // TODO: add the logo to Media and reference it here, e.g. 'main_icon'
        Owner: "{{PUBLISHER}}",
        OwnerPreText: "Product of"
    },
    DateFormat: {
        ShortDate: "d mmm yyyy",
        LongDate: "dd mmmm, yyyy",
        FlowFormat: "yyyy-mm-dd"    // every date sent to a flow uses this
    },
    EnvironmentVariables: {
        ConfigKey: "Config"         // TODO: Key of this environment's row in {{APP}}_Configs
    },
    // Every pixel value is a Tablet-layout base value times fxDesignScale.
    Layout: {
        MaxContainerWidth: 720 * fxDesignScale,
        MenuMaxExpandedHeight: 320 * fxDesignScale,     // cmp_MenuHeader MaxExpandedHeight
        ModalMaxWidth: 320 * fxDesignScale,
        SpinnerSize: 48 * fxDesignScale,                // cmp_LoadingSpinner and the splash spinner
        SubPageHeaderHeight: 48 * fxDesignScale,
        Splash: { LogoSize: 120 * fxDesignScale },
        // Feature: examples; keep only the ones a feature in this app uses.
        BadgeHeight: 20 * fxDesignScale,
        ListMinWidth: 368 * fxDesignScale,
        MaxDetailContainerWidth: 344 * fxDesignScale,
        MaxSummaryHeight: If(fxAppScreenSize = fxEnum.ScreenSizes.Desktop, 62.5, 166.5) * fxDesignScale
    },
    NotificationTimeOut: 5000,
    Roles: {
        // TODO: copy the security role names from Dataverse, do not type them
        Admin: "{{ORG}}_{{APP}} Admin",
        Approver: "{{ORG}}_{{APP}} Approver"
    },
    // Feature: only when a configurable text substitutes a value (here a word-count limit message).
    Placeholders: {
        WordCount: "{WordCount}"
    },
    Strings: {
        ConfirmExitMessage: "You may have unsaved changes. Are you sure you want to leave?",
        ErrorLogFailed: "Failed to report the error.",
        Loading: "Loading",
        MaintenanceMessage: "The app is down for maintenance. Please try again later.",
        NoItemsMessage: "No items to display.",
        NonAuthorizedMessage: "You don't have access to this app. Contact an administrator to request access.",
        RolesLoadFailed: "We couldn't load your access. Please try again, or contact an administrator if this keeps happening.",
        // TODO: one message per rule in fnValidate<Thing>; validation ErrorMessage values come from here.
        ErrorMessages: {
            Required: "This field is required."
        },
        Notifications: {
            ErrorOccurred: "An error has occurred. Please try again or contact an administrator.",
            ValidationFailed: "Some fields need your attention. Please review them and try again.",
            RequestSubmitted: "Your request was submitted."
        },
        Buttons: {
            Back: "Back",
            Cancel: "Cancel",
            Confirm: "Confirm",
            Leave: "Leave",
            Retry: "Retry",
            Save: "Save",
            Stay: "Stay",
            Submit: "Submit"
        },
        ConfirmationModalTitles: {
            Submit: "Submit request",
            UnsavedChanges: "Unsaved changes"
        },
        ConfirmationModalBodies: {
            Submit: "Are you sure you want to submit this request?",
            UnsavedChanges: "You have unsaved changes. Leave without saving?"
        },
        // TODO: one title per screen
        ScreenTitles: {
            Home: "Home",
            FAQ: "Frequently asked questions",
            Maintenance: "Under maintenance",
            NonAuthorized: "No access",
            Thing: "Thing details"
        },
        SectionTitles: {
            Details: "Details"
        }
    }
};

// Business configuration: one row per environment in {{APP}}_Configs.
fxConfig = LookUp(
    {{APP}}_Configs,
    Key = fxAppDefaults.EnvironmentVariables.ConfigKey
);
// TODO: derive parsed config values here once, e.g. fxConfigApproverEmails = Split(fxConfig.'Approver Emails', ";");
// A standard column missing from this environment's table: derive it here once, tell the user, and read the derived name, e.g.
// fxIsMaintenanceMode = false;   // TODO: add Maintenance Mode (Yes/No) to {{APP}}_Configs, then read fxConfig.'Maintenance Mode'

//-----User Information-----//
fxUser = LookUp(Users, 'Azure AD Object ID' = User().EntraObjectId);

// One flag per role in fxAppDefaults.Roles. Screens test these, never colUserRoles.
fxIsUserAdmin    = fxAppDefaults.Roles.Admin    in colUserRoles.Name;
fxIsUserApprover = fxAppDefaults.Roles.Approver in colUserRoles.Name;

//-----Layout-----//
// TODO: 1 = app created with the Tablet layout, 2 = Phone layout.
// Phone-layout apps use coordinates double those of Tablet-layout apps; breakpoints, fxTheme sizes and fxAppDefaults.Layout are multiplied by this.
// Its own named formula: inside fxAppDefaults it would be circular (fxAppDefaults.Layout reads fxAppScreenSize).
fxDesignScale = 1;

// Min() catches a phone held sideways: wide but short.
fxAppScreenSize = If(
    Min(App.Width, App.Height) <= fxEnum.ScreenBreakPoints.SM, fxEnum.ScreenSizes.Mobile,
    App.Width <= fxEnum.ScreenBreakPoints.MD,                  fxEnum.ScreenSizes.Tablet,
    fxEnum.ScreenSizes.Desktop
);
fxIsMobileLayout = (fxAppScreenSize = fxEnum.ScreenSizes.Mobile);

//-----ENUM-----//
fxEnum = {
    MenuNames: { Home: "Home", FAQ: "FAQ" },
    ModalActions: { Cancel: "Cancel", Confirm: "Confirm", Leave: "Leave" },
    // TODO: one <Thing>Fields record per validated record: the validation Keys, holding Dataverse logical column names, e.g.
    // RequestFields: { Title: "{{PREFIX}}_title", DueDate: "{{PREFIX}}_duedate" },
    ScreenBreakPoints: { SM: 540 * fxDesignScale, MD: 1124 * fxDesignScale },
    ScreenSizes: { Mobile: 1, Tablet: 2, Desktop: 3 }
};

//-----Navigation-----//
// A row has a TargetScreen or a TargetLink, not both. Visibility is an expression.
fxMenuItems = Table(
    { MenuName: fxEnum.MenuNames.Home, MenuIcon: fnOverrideSVGColor(fxSVG.Home, fxTheme.Colors.Neutral200), IsVisible: true,
      TargetScreen: scr_Home, TargetLink: "" },
    // Optional: delete this row if the app has no scr_FAQ.
    { MenuName: fxEnum.MenuNames.FAQ,  MenuIcon: fnOverrideSVGColor(fxSVG.Help, fxTheme.Colors.Neutral200), IsVisible: true,
      TargetScreen: scr_FAQ,  TargetLink: "" }
);
// Only the columns cmp_MenuHeader's MenuItems declares (library-catalog.md): pass a table input exactly its columns.
fxCurrentUserMenuItems = ShowColumns(Filter(fxMenuItems, IsVisible), MenuName, MenuIcon, TargetScreen, TargetLink);

//-----Themes-----//
// Sample palette. Swap the values for the brand; keep every group and token name.
// When a token is added or changed, update the library components' default AppTheme too.
// Sizes, radius and spacing are Tablet-layout values times fxDesignScale.
fxTheme = {
    Colors: {
        Primary10: ColorValue("#DFECF6"), Primary20: ColorValue("#C9DEF0"), Primary30: ColorValue("#B3D1EA"), Primary40: ColorValue("#9DC3E4"), Primary50: ColorValue("#87B6DE"),
        Primary60: ColorValue("#71A8D8"), Primary70: ColorValue("#5B9AD2"), Primary80: ColorValue("#458DCC"), Primary90: ColorValue("#2F7FC6"), Primary100: ColorValue("#0F6CBD"),
        PrimaryDark10: ColorValue("#020B13"), PrimaryDark20: ColorValue("#031626"), PrimaryDark30: ColorValue("#042039"), PrimaryDark40: ColorValue("#062B4C"), PrimaryDark50: ColorValue("#08365E"),
        PrimaryDark60: ColorValue("#094171"), PrimaryDark70: ColorValue("#0A4C84"), PrimaryDark80: ColorValue("#0C5697"), PrimaryDark90: ColorValue("#0E61AA"),

        Secondary10: ColorValue("#EBE8F6"), Secondary20: ColorValue("#DED8F0"), Secondary30: ColorValue("#D0C7EA"), Secondary40: ColorValue("#C3B7E3"), Secondary50: ColorValue("#B5A7DD"),
        Secondary60: ColorValue("#A797D7"), Secondary70: ColorValue("#9A87D0"), Secondary80: ColorValue("#8C76CA"), Secondary90: ColorValue("#7F66C4"), Secondary100: ColorValue("#6B4FBB"),
        SecondaryDark10: ColorValue("#0B0813"), SecondaryDark20: ColorValue("#151025"), SecondaryDark30: ColorValue("#201838"), SecondaryDark40: ColorValue("#2B204B"), SecondaryDark50: ColorValue("#36285E"),
        SecondaryDark60: ColorValue("#402F70"), SecondaryDark70: ColorValue("#4B3783"), SecondaryDark80: ColorValue("#563F96"), SecondaryDark90: ColorValue("#6047A8"),

        // Neutral00 surfaces, 10 page background, 30 dividers, 40 borders, 60 disabled fill, 120 secondary text, 200 body text
        Neutral00: ColorValue("#FFFFFF"), Neutral10: ColorValue("#F7F8FA"), Neutral20: ColorValue("#EFF1F4"), Neutral30: ColorValue("#E4E7EB"), Neutral40: ColorValue("#D6DADF"),
        Neutral50: ColorValue("#C5CAD1"), Neutral60: ColorValue("#B3B9C1"), Neutral70: ColorValue("#A0A7B1"), Neutral80: ColorValue("#8E95A0"), Neutral90: ColorValue("#7C8490"),
        Neutral100: ColorValue("#6A727F"), Neutral110: ColorValue("#5B6370"), Neutral120: ColorValue("#4D5562"), Neutral130: ColorValue("#414854"), Neutral140: ColorValue("#363C47"),
        Neutral150: ColorValue("#2C313A"), Neutral160: ColorValue("#23272F"), Neutral170: ColorValue("#1B1F25"), Neutral180: ColorValue("#14171C"), Neutral190: ColorValue("#0C0E12"),
        Neutral200: ColorValue("#000000"),

        // Status only. 10 background, 50 border/icon on 10, 100 the status colour, 200 text on 10.
        Success10: ColorValue("#EAF2EA"), Success50: ColorValue("#8CB88E"), Success100: ColorValue("#2E7D32"), Success200: ColorValue("#19451C"),
        Warning10: ColorValue("#F9F1E6"), Warning50: ColorValue("#E0B473"), Warning100: ColorValue("#C77700"), Warning200: ColorValue("#6D4100"),
        Error10: ColorValue("#F9EAEA"), Error50: ColorValue("#E08989"), Error100: ColorValue("#C62828"), Error200: ColorValue("#6D1616"),
        Info10: ColorValue("#E8F1FA"), Info50: ColorValue("#81B2E1"), Info100: ColorValue("#1A73C9"), Info200: ColorValue("#0E3F6F"),

        // Accent hues: charts and categorical data
        Teal10: ColorValue("#DFF0EF"), Teal20: ColorValue("#C9E5E3"), Teal30: ColorValue("#B3DAD8"), Teal40: ColorValue("#9DCFCD"), Teal50: ColorValue("#87C4C2"),
        Teal60: ColorValue("#71BAB6"), Teal70: ColorValue("#5BAFAB"), Teal80: ColorValue("#45A4A0"), Teal90: ColorValue("#2F9994"), Teal100: ColorValue("#0F8A84"),
        Rose10: ColorValue("#F7E4EB"), Rose20: ColorValue("#F1D1DE"), Rose30: ColorValue("#ECBED0"), Rose40: ColorValue("#E6ABC3"), Rose50: ColorValue("#E098B5"),
        Rose60: ColorValue("#DB84A7"), Rose70: ColorValue("#D5719A"), Rose80: ColorValue("#D05E8C"), Rose90: ColorValue("#CA4B7F"), Rose100: ColorValue("#C2306B"),

        // Semantic aliases: keep each equal to the ramp value it names
        ScreenBG: ColorValue("#F7F8FA"),   // Neutral10
        Link: ColorValue("#0F6CBD"),       // Primary100
        Email: ColorValue("#0F6CBD"),      // Primary100
        Caption: ColorValue("#6B4FBB"),    // Secondary100
        ModalBG: RGBA(0, 0, 0, 0.4),
        SpinnerBG: RGBA(0, 0, 0, 0.1)
    },
    Typography: {
        FontFamily: Font.'Segoe UI',
        Size: {
            BodyXS: 10 * fxDesignScale, BodySM: 12 * fxDesignScale, BodyMD: 14 * fxDesignScale, BodyLG: 16 * fxDesignScale, BodyXL: 18 * fxDesignScale,
            HeadingXS: 10 * fxDesignScale, HeadingSM: 12 * fxDesignScale, HeadingMD: 14 * fxDesignScale, HeadingLG: 16 * fxDesignScale, HeadingXL: 18 * fxDesignScale,
            Button: 14 * fxDesignScale, Caption: 12 * fxDesignScale, Link: 14 * fxDesignScale, Email: 14 * fxDesignScale
        }
    },
    BorderRadius: { S: 2 * fxDesignScale, M: 4 * fxDesignScale, L: 8 * fxDesignScale, XL: 12 * fxDesignScale },
    Spacing: {
        '2XS': 1 * fxDesignScale, XS: 2 * fxDesignScale, S: 4 * fxDesignScale, M: 6 * fxDesignScale,
        L: 8 * fxDesignScale, XL: 10 * fxDesignScale, '2XL': 12 * fxDesignScale, '3XL': 16 * fxDesignScale
    },
    Other: { PxToPtConversionFactor: 0.75 }
};

//-----SVG-----//
// Fluent UI System Icons, 20px regular, one placeholder fill (#000000) on the root <svg>.
// Name icons by meaning; recolour at the point of use with fnOverrideSVGColor.
fxSVG = {
    Home: "data:image/svg+xml;utf8," & EncodeUrl("<svg viewBox='0 0 20 20' fill='#000000' xmlns='http://www.w3.org/2000/svg'><path d='M8.9975 2.38811C9.56767 1.87584 10.4323 1.87584 11.0025 2.38811L16.5025 7.32965C16.8191 7.61414 17 8.01977 17 8.44544V15.4996C17 16.328 16.3284 16.9996 15.5 16.9996H13C12.1716 16.9996 11.5 16.328 11.5 15.4996V11.9996C11.5 11.7234 11.2761 11.4996 11 11.4996H9C8.72386 11.4996 8.5 11.7234 8.5 11.9996V15.4996C8.5 16.328 7.82843 16.9996 7 16.9996H4.5C3.67157 16.9996 3 16.328 3 15.4996V8.44544C3 8.01977 3.18086 7.61414 3.4975 7.32965L8.9975 2.38811ZM10.3342 3.13197C10.1441 2.96122 9.85589 2.96122 9.66583 3.13197L4.16583 8.07351C4.06029 8.16834 4 8.30355 4 8.44544V15.4996C4 15.7757 4.22386 15.9996 4.5 15.9996H7C7.27614 15.9996 7.5 15.7757 7.5 15.4996V11.9996C7.5 11.1711 8.17157 10.4996 9 10.4996H11C11.8284 10.4996 12.5 11.1711 12.5 11.9996V15.4996C12.5 15.7757 12.7239 15.9996 13 15.9996H15.5C15.7761 15.9996 16 15.7757 16 15.4996V8.44544C16 8.30355 15.9397 8.16834 15.8342 8.07351L10.3342 3.13197Z'/></svg>"),
    Help: "data:image/svg+xml;utf8," & EncodeUrl("<svg viewBox='0 0 20 20' fill='#000000' xmlns='http://www.w3.org/2000/svg'><path d='M10 2C14.4183 2 18 5.58172 18 10C18 14.4183 14.4183 18 10 18C5.58172 18 2 14.4183 2 10C2 5.58172 5.58172 2 10 2ZM10 3C6.13401 3 3 6.13401 3 10C3 13.866 6.13401 17 10 17C13.866 17 17 13.866 17 10C17 6.13401 13.866 3 10 3ZM10 13.5C10.4142 13.5 10.75 13.8358 10.75 14.25C10.75 14.6642 10.4142 15 10 15C9.58579 15 9.25 14.6642 9.25 14.25C9.25 13.8358 9.58579 13.5 10 13.5ZM10 5.5C11.3807 5.5 12.5 6.61929 12.5 8C12.5 8.72959 12.1848 9.40774 11.6513 9.8771L11.4967 10.0024L11.2782 10.1655L11.1906 10.2372C11.1348 10.2851 11.0835 10.3337 11.0346 10.3859C10.6963 10.7464 10.5 11.2422 10.5 12C10.5 12.2761 10.2761 12.5 10 12.5C9.72386 12.5 9.5 12.2761 9.5 12C9.5 10.988 9.79312 10.2475 10.3054 9.70162C10.4165 9.5832 10.532 9.47988 10.6609 9.37874L10.9076 9.19439L11.0256 9.09468C11.325 8.81435 11.5 8.42206 11.5 8C11.5 7.17157 10.8284 6.5 10 6.5C9.17157 6.5 8.5 7.17157 8.5 8C8.5 8.27614 8.27614 8.5 8 8.5C7.72386 8.5 7.5 8.27614 7.5 8C7.5 6.61929 8.61929 5.5 10 5.5Z'/></svg>"),
    Dismiss: "data:image/svg+xml;utf8," & EncodeUrl("<svg viewBox='0 0 20 20' fill='#000000' xmlns='http://www.w3.org/2000/svg'><path d='M4.08859 4.21569L4.14645 4.14645C4.32001 3.97288 4.58944 3.9536 4.78431 4.08859L4.85355 4.14645L10 9.293L15.1464 4.14645C15.32 3.97288 15.5894 3.9536 15.7843 4.08859L15.8536 4.14645C16.0271 4.32001 16.0464 4.58944 15.9114 4.78431L15.8536 4.85355L10.707 10L15.8536 15.1464C16.0271 15.32 16.0464 15.5894 15.9114 15.7843L15.8536 15.8536C15.68 16.0271 15.4106 16.0464 15.2157 15.9114L15.1464 15.8536L10 10.707L4.85355 15.8536C4.67999 16.0271 4.41056 16.0464 4.21569 15.9114L4.14645 15.8536C3.97288 15.68 3.9536 15.4106 4.08859 15.2157L4.14645 15.1464L9.293 10L4.14645 4.85355C3.97288 4.67999 3.9536 4.41056 4.08859 4.21569L4.14645 4.14645L4.08859 4.21569Z'/></svg>")
};

// Themed loading spinner (pp-canvas-visuals, generated-graphics.md): arc in Primary100, faint ring in Neutral200.
// Screens pass it to cmp_LoadingSpinner (SpinnerImage); the splash shows it in an Image control.
fxSpinnerImage = "data:image/svg+xml;utf8," & EncodeUrl(
    "<svg xmlns='http://www.w3.org/2000/svg' width='180' height='180' viewBox='0 0 24 24'>
       <g fill='none' stroke-linecap='round' stroke-width='2'>
         <path stroke='" & fnColorToHex(fxTheme.Colors.Primary100) & "' stroke-dasharray='18' d='M12 3c4.97 0 9 4.03 9 9'>
           <animateTransform attributeName='transform' type='rotate' values='0 12 12;360 12 12' dur='1.5s' repeatCount='indefinite'/>
         </path>
         <path stroke='" & fnColorToHex(fxTheme.Colors.Neutral200) & "' opacity='0.2' d='M12 3a9 9 0 1 1 0 18a9 9 0 1 1 0-18Z'/>
       </g>
     </svg>"
);

//-----Regex-----//
// Power Fx string escaping applies before the regex engine sees the pattern.
// Feature: Word is an example (word counting); keep only the patterns this app uses.
fxRegex = {
    Word: "[^\r\n\t\s/\.\,]+[\r\n\t\s/\.\,]*"
};

//-----Screen Abbreviations-----//
// Every screen and its abbreviation. Controls are <Abbr>_<type>_<PascalName>.
// scr_Splash         SS
// scr_Home           HS
// scr_NonAuthorized  NA
// scr_Maintenance    MS
// scr_FAQ            FS
// TODO: add each feature screen, e.g. scr_RequestDetails  RD

//-----User Defined Types-----//
// One row per rule; Key is the fxEnum.<Thing>Fields member of the column the message belongs to.
typeValidationError := Type([
    { Key: Text, ErrorMessage: Text, IsError: Boolean }
]);
// TODO: declare shared record types here, e.g. typeRequest := Type({ Id: GUID, Title: Text });

//-----User Defined Functions-----//

// Theme colour to "#RRGGBB" for HTML and SVG. Alpha is dropped.
fnColorToHex(scpColor: Color): Text = Mid(JSON(scpColor), 2, 7);

// Recolour an fxSVG data URI: replaces the first fill/stroke colour that is not 'none'.
fnOverrideSVGColor(scpSVG: Text, scpColor: Color): Text =
With(
    {
        // First fill/stroke colour that isn't 'none', e.g. "%23000000" or "white"
        tmpCurrentColor: First(
            Filter(
                MatchAll(
                    scpSVG,
                    "(?:fill|stroke)%3D%27(?<SVGColor>%23[0-9A-Fa-f]{3,8}|[A-Za-z]+)%27"
                ),
                SVGColor <> "none"
            )
        ).SVGColor,
        tmpNewColor: EncodeUrl(fnColorToHex(scpColor))
    },
    If(
        IsBlank(tmpCurrentColor),
        scpSVG,
        Substitute(scpSVG, "%27" & tmpCurrentColor & "%27", "%27" & tmpNewColor & "%27")
    )
);

// Writes one row to the error log. Returns true when the row was written.
fnPatchError(scpErrorMessage: Text, scpFunction: Text, scpTrace: Text, scpAdditionalDetails: Text): Boolean = {
    IfError(
        Patch(
            '{{APP}}_Errors',
            Defaults('{{APP}}_Errors'),
            {
                'Error Message': scpErrorMessage,
                Function: scpFunction,
                'Error Trace': scpTrace,
                'Additional Details': scpAdditionalDetails,
                'Source Type': 'Source Type ({{APP}}_Errors)'.'Power Apps',
                Location: App.ActiveScreen.Name,
                Timestamp: Now(),
                User: fxUser
            }
        );
        true,
        false
    )
};

// Writes one error-log row per entry of an Errors() table serialised with JSON(), all in one Collect.
// Expects Message, Function and Error columns (see the save idiom in error-handling).
fnPatchErrorFromErrorsObject(scpErrorsJSON: Text): Void = {
    IfError(
        Collect(
            '{{APP}}_Errors',
            ForAll(
                ParseJSON(scpErrorsJSON) As tmpError,
                {
                    'Error Message': Text(tmpError.Message),
                    Function: Text(tmpError.Function),
                    'Error Trace': JSON(tmpError),
                    'Additional Details': Text(tmpError.Error),
                    'Source Type': 'Source Type ({{APP}}_Errors)'.'Power Apps',
                    Location: App.ActiveScreen.Name,
                    Timestamp: Now(),
                    User: fxUser
                }
            )
        ),
        Notify(fxAppDefaults.Strings.ErrorLogFailed, NotificationType.Error, fxAppDefaults.NotificationTimeOut)
    )
};

// TODO: add the app's own functions here:
//   fnCollect<Thing>(…): Void                       data loaders
//   fnSave<Thing>(…): Boolean                       saves, with the IfError save idiom from error-handling; true on success
//   fnValidate<Thing>(scp<Thing>: type<Thing>): typeValidationError
