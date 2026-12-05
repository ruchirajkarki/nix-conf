{
  pkgs,
  username,
  ...
}: {
  system = {
    stateVersion = 5;
    primaryUser = username;

    defaults = {
      dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.15;
        show-recents = false;
        orientation = "right";
        static-only = true;
        tilesize = 24;
        magnification = true;
        minimize-to-application = true;
        # Keep Spaces in a fixed order instead of reshuffling by recent use.
        mru-spaces = false;

        # Hot corners: 1 = disabled
        wvous-tl-corner = 1;
        wvous-tr-corner = 1;
        wvous-bl-corner = 1;
        wvous-br-corner = 1;

        # --- not managed (null = leave macOS as-is) ---
        # Whether to display the appswitcher on all displays or only the main one. The
        # default is false.
        # Type: boolean
        appswitcher-all-displays = null;
        # Whether to hide Dashboard as a Space. The default is false.
        # Type: boolean
        dashboard-in-overlay = null;
        # Enable spring loading for all Dock items. The default is false.
        # Type: boolean
        enable-spring-load-actions-on-all-items = null;
        # Sets the speed of the Mission Control animations. The default is given in the
        # example.
        # Type: floating point number
        expose-animation-duration = null;
        # Whether to group windows by application in Mission Control's Exposé. The
        # default is false.
        # Type: boolean
        expose-group-apps = null;
        # Magnified icon size on hover. The default is 16.
        # Type: integer between 16 and 128 (both inclusive)
        largesize = null;
        # Animate opening applications from the Dock. The default is true.
        # Type: boolean
        launchanim = null;
        # Set the minimize/maximize window effect. The default is genie.
        # Type: one of "genie", "suck", "scale"
        mineffect = "scale";
        # Enable highlight hover effect for the grid view of a stack in the Dock.
        # Type: boolean
        mouse-over-hilite-stack = null;
        # Persistent applications, spacers, files, and folders in the dock.
        # Type: (list of (attribute-tagged union with choices: app, file, folder, spacer or (string or absolute path) convertible to it))
        persistent-apps = null;
        # Persistent files, and folders in the dock.
        # Type: (list of (attribute-tagged union with choices: file, folder or (string or absolute path) convertible to it))
        persistent-others = null;
        # Scroll up on a Dock icon to show all Space's opened windows for an app, or
        # open stack. The default is false.
        # Type: boolean
        scroll-to-open = null;
        # Show indicator lights for open applications in the Dock. The default is true.
        # Type: boolean
        show-process-indicators = null;
        # Whether to enable trackpad gestures (three- or four-finger vertical swipe) to
        # show App Exposé. The default is false. This feature interacts with
        # `system.defaults.trackpad.TrackpadFourFingerVertSwipeGesture` and
        # `system.defaults.trackpad.TrackpadThreeFingerVertSwipeGesture` to determine
        # which gesture triggers App Exposé.
        # Type: boolean
        showAppExposeGestureEnabled = null;
        # Whether to enable four-finger spread gesture to show the Desktop. The default
        # is false.
        # Type: boolean
        showDesktopGestureEnabled = null;
        # Whether to enable four-finger pinch gesture to show the Launchpad. The
        # default is false.
        # Type: boolean
        showLaunchpadGestureEnabled = null;
        # Whether to enable trackpad gestures (three- or four-finger vertical swipe) to
        # show Mission Control. The default is false. This feature interacts with
        # `system.defaults.trackpad.TrackpadFourFingerVertSwipeGesture` and
        # `system.defaults.trackpad.TrackpadThreeFingerVertSwipeGesture` to determine
        # which gesture triggers Mission Control.
        # Type: boolean
        showMissionControlGestureEnabled = null;
        # Whether to make icons of hidden applications tranclucent. The default is
        # false.
        # Type: boolean
        showhidden = null;
        # Allow for slow-motion minimize effect while holding Shift key. The default is
        # false.
        # Type: boolean
        slow-motion-allowed = null;
      };

      finder = {
        _FXShowPosixPathInTitle = true;
        _FXSortFoldersFirst = true;
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        FXDefaultSearchScope = "SCcf"; # search the current folder
        FXEnableExtensionChangeWarning = false;
        FXPreferredViewStyle = "Nlsv"; # list view
        FXRemoveOldTrashItems = true; # empty Trash items after 30 days
        NewWindowTarget = "Home";
        QuitMenuItem = true;
        ShowPathbar = true;
        ShowStatusBar = true;
        ShowExternalHardDrivesOnDesktop = true;
        ShowHardDrivesOnDesktop = true;
        ShowMountedServersOnDesktop = true;
        ShowRemovableMediaOnDesktop = true;

        # --- not managed (null = leave macOS as-is) ---
        # Whether to show icons on the desktop or not. The default is true.
        # Type: boolean
        CreateDesktop = null;
        # Sets the URI to open when NewWindowTarget is "Other". Spaces and similar
        # characters must be escaped. If the value is invalid, Finder will open your
        # home directory. Example: "file:///Users/foo/long%20cat%20pics". The default
        # is unset.
        # Type: string
        NewWindowTargetPath = null;
        # Resize columns to fit filenames. The default is false.
        # Type: boolean
        _FXEnableColumnAutoSizing = null;
        # Keep folders on top when sorting by name on the desktop. The default is
        # false.
        # Type: boolean
        _FXSortFoldersFirstOnDesktop = null;
      };

      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
        TrackpadThreeFingerDrag = true;

        # --- not managed (null = leave macOS as-is) ---
        # Whether to enable haptic feedback. The default is true.
        # Type: boolean
        ActuateDetents = null;
        # 0 to enable Silent Clicking, 1 to disable. The default is 1.
        # Type: one of 0, 1
        ActuationStrength = null;
        # Whether to enable drag lock. The default is false.
        # Type: boolean
        DragLock = null;
        # Whether to enable tap to drag. The default is false.
        # Type: boolean
        Dragging = null;
        # For normal click: 0 for light clicking, 1 for medium, 2 for firm. The default
        # is 1.
        # Type: one of 0, 1, 2
        FirstClickThreshold = null;
        # Whether to disable force click. The default is false.
        # Type: boolean
        ForceSuppressed = null;
        # For force touch: 0 for light clicking, 1 for medium, 2 for firm. The default
        # is 1.
        # Type: one of 0, 1, 2
        SecondClickThreshold = null;
        # Whether to enable secondary click: 0 to disable, 1 to set bottom-left corner,
        # 2 to set bottom-right corner. The default is 0.
        # Type: one of 0, 1, 2
        TrackpadCornerSecondaryClick = null;
        # Whether to enable four-finger horizontal swipe gesture: 0 to disable, 2 to
        # swipe between full-screen applications. The default is 0.
        # Type: one of 0, 2
        TrackpadFourFingerHorizSwipeGesture = null;
        # Whether to enable four-finger pinch gesture (spread shows the Desktop, pinch
        # shows the Launchpad): 0 to disable, 2 to enable. The default is 0. This
        # setting interacts with `system.defaults.dock.showDesktopGestureEnabled` and
        # `system.defaults.dock.showLaunchpadGestureEnabled` to determine whether
        # gestures are enabled for the Desktop, Launchpad, or both.
        # Type: one of 0, 2
        TrackpadFourFingerPinchGesture = null;
        # 0 to disable four finger vertical swipe gestures, 2 to enable (down for
        # Mission Control, up for App Exposé). The default is 2. When both three- and
        # four-finger vertical swipe gestures are enabled, the three-finger variant
        # takes precedence. This setting interacts with
        # `system.defaults.dock.showAppExposeGestureEnabled` and
        # `system.defaults.dock.showMissionControlGestureEnabled` to determine whether
        # vertical swipe gestures are enabled for App Exposé, Mission Control, or both.
        # Type: one of 0, 2
        TrackpadFourFingerVertSwipeGesture = null;
        # Whether to use inertia when scrolling. The default is true.
        # Type: boolean
        TrackpadMomentumScroll = null;
        # Whether to enable two-finger pinch gesture for zooming in and out. The
        # default is false.
        # Type: boolean
        TrackpadPinch = null;
        # Whether to enable two-finger rotation gesture. The default is false.
        # Type: boolean
        TrackpadRotate = null;
        # Whether to enable three-finger horizontal swipe gesture: 0 to disable, 1 to
        # swipe between pages, 2 to swipe between full-screen applications. The default
        # is 2.
        # Type: one of 0, 1, 2
        TrackpadThreeFingerHorizSwipeGesture = null;
        # Whether to enable three-finger tap gesture: 0 to disable, 2 to trigger Look
        # up & data detectors. The default is 2.
        # Type: one of 0, 2
        TrackpadThreeFingerTapGesture = null;
        # Whether to enable three-finger vertical swipe gesture (down for Mission
        # Control, up for App Exposé): 0 to disable, 2 to enable. The default is 2.
        # This setting interacts with
        # `system.defaults.dock.showAppExposeGestureEnabled` and
        # `system.defaults.dock.showMissionControlGestureEnabled` to determine whether
        # vertical swipe gestures are enabled for App Exposé, Mission Control, or both.
        # Type: one of 0, 2
        TrackpadThreeFingerVertSwipeGesture = null;
        # Whether to enable smart zoom when double-tapping with two fingers. The
        # default is false.
        # Type: boolean
        TrackpadTwoFingerDoubleTapGesture = null;
        # Whether to enable two-finger swipe-from-right-edge gesture: 0 to disable, 3
        # to open Notification Center. The default is 0.
        # Type: one of 0, 3
        TrackpadTwoFingerFromRightEdgeSwipeGesture = null;
      };

      NSGlobalDomain = {
        "com.apple.swipescrolldirection" = true;
        "com.apple.sound.beep.feedback" = 0;
        AppleInterfaceStyle = "Dark";
        AppleKeyboardUIMode = 3;
        ApplePressAndHoldEnabled = false;
        InitialKeyRepeat = 15;
        KeyRepeat = 3;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
        NSAutomaticWindowAnimationsEnabled = false;
        NSDocumentSaveNewDocumentsToCloud = false;
        NSNavPanelExpandedStateForSaveMode = true;
        NSNavPanelExpandedStateForSaveMode2 = true;
        # Ctrl+Cmd+drag anywhere on a window to move it.
        NSWindowShouldDragOnGesture = true;

        # --- not managed (null = leave macOS as-is) ---
        # Enables swiping left or right with two fingers to navigate backward or
        # forward. The default is true.
        # Type: boolean
        AppleEnableMouseSwipeNavigateWithScrolls = null;
        # Enables swiping left or right with two fingers to navigate backward or
        # forward. The default is true.
        # Type: boolean
        AppleEnableSwipeNavigateWithScrolls = null;
        # Sets the level of font smoothing (sub-pixel font rendering).
        # Type: one of 0, 1, 2
        AppleFontSmoothing = null;
        # Whether to use 24-hour or 12-hour time. The default is based on region
        # settings.
        # Type: boolean
        AppleICUForce24HourTime = null;
        # Set icon and widget style To set to default mode, set this to `null` and
        # you'll need to manually run {command}`defaults delete -g
        # AppleIconAppearanceTheme`. This option requires logging out and logging back
        # in to apply.
        # Type: one of "RegularDark", "RegularAutomatic", "ClearLight", "ClearDark", "ClearAutomatic", "TintedLight", "TintedDark", "TintedAutomatic"
        AppleIconAppearanceTheme = null;
        # Whether to automatically switch between light and dark mode. The default is
        # false.
        # Type: boolean
        AppleInterfaceStyleSwitchesAutomatically = null;
        # Whether to use centimeters (metric) or inches (US, UK) as the measurement
        # unit. The default is based on region settings.
        # Type: one of "Centimeters", "Inches"
        AppleMeasurementUnits = null;
        # Whether to use the metric system. The default is based on region settings.
        # Type: one of 0, 1
        AppleMetricUnits = null;
        # Whether to tint the current window background with the color of the system
        # wallpaper. The default is to tint the current window background with the
        # color of the system wallpaper, so the setting is inverted.
        # Type: boolean
        AppleReduceDesktopTinting = null;
        # Jump to the spot that's clicked on the scroll bar. The default is false.
        # Type: boolean
        AppleScrollerPagingBehavior = null;
        # Whether to show all file extensions in Finder. The default is false.
        # Type: boolean
        AppleShowAllExtensions = null;
        # Whether to always show hidden files. The default is false.
        # Type: boolean
        AppleShowAllFiles = null;
        # When to show the scrollbars. Options are 'WhenScrolling', 'Automatic' and
        # 'Always'.
        # Type: one of "WhenScrolling", "Automatic", "Always"
        AppleShowScrollBars = null;
        # Whether or not to switch to a workspace that has a window of the application
        # open, that is switched to. The default is true.
        # Type: boolean
        AppleSpacesSwitchOnActivate = null;
        # Whether to use Celsius or Fahrenheit. The default is based on region
        # settings.
        # Type: one of "Celsius", "Fahrenheit"
        AppleTemperatureUnit = null;
        # Sets the window tabbing when opening a new document: 'manual', 'always', or
        # 'fullscreen'. The default is 'fullscreen'.
        # Type: one of "manual", "always", "fullscreen"
        AppleWindowTabbingMode = null;
        # Whether to enable inline predictive text. The default is true.
        # Type: boolean
        NSAutomaticInlinePredictionEnabled = null;
        # Whether to disable the automatic termination of inactive apps.
        # Type: boolean
        NSDisableAutomaticTermination = null;
        # Whether to enable smooth scrolling. The default is true.
        # Type: boolean
        NSScrollAnimationEnabled = null;
        # Sets the padding around status icons in the menu bar.
        # Type: signed integer
        NSStatusItemSelectionPadding = null;
        # Sets the spacing between status icons in the menu bar.
        # Type: signed integer
        NSStatusItemSpacing = null;
        # Sets the size of the finder sidebar icons: 1 (small), 2 (medium) or 3
        # (large). The default is 3.
        # Type: one of 1, 2, 3
        NSTableViewDefaultSizeMode = null;
        # Whether to display ASCII control characters using caret notation in standard
        # text views. The default is false.
        # Type: boolean
        NSTextShowsControlCharacters = null;
        # Whether to enable the focus ring animation. The default is true.
        # Type: boolean
        NSUseAnimatedFocusRing = null;
        # Sets the speed of window resizing. The default is given in the example.
        # Type: floating point number
        NSWindowResizeTime = 0.001;
        # Whether to use the expanded print panel by default. The default is false.
        # Type: boolean
        PMPrintingExpandedStateForPrint = null;
        # Whether to use the expanded print panel by default. The default is false.
        # Type: boolean
        PMPrintingExpandedStateForPrint2 = null;
        # Whether to autohide the menu bar. The default is false.
        # Type: boolean
        _HIHideMenuBar = null;
        # Use F1, F2, etc. keys as standard function keys.
        # Type: boolean
        "com.apple.keyboard.fnState" = null;
        # Configures the trackpad tap behavior. Mode 1 enables tap to click.
        # Type: value 1 (singular enum)
        "com.apple.mouse.tapBehavior" = null;
        # Apple menu > System Preferences > Sound Sets the beep/alert volume level from
        # 0.000 (muted) to 1.000 (100% volume). 75% = 0.7788008 50% = 0.6065307 25% =
        # 0.4723665
        # Type: floating point number
        "com.apple.sound.beep.volume" = null;
        # Set the spring loading delay for directories. The default is given in the
        # example.
        # Type: floating point number
        "com.apple.springing.delay" = null;
        # Whether to enable spring loading (expose) for directories.
        # Type: boolean
        "com.apple.springing.enabled" = null;
        # Whether to enable trackpad secondary click. The default is true.
        # Type: boolean
        "com.apple.trackpad.enableSecondaryClick" = null;
        # Whether to enable trackpad force click.
        # Type: boolean
        "com.apple.trackpad.forceClick" = null;
        # Configures the trackpad tracking speed (0 to 3). The default is "1".
        # Type: floating point number
        "com.apple.trackpad.scaling" = null;
        # Configures the trackpad corner click behavior. Mode 1 enables right click.
        # Type: value 1 (singular enum)
        "com.apple.trackpad.trackpadCornerClickBehavior" = null;
      };

      controlcenter = {
        BatteryShowPercentage = true;

        # --- not managed (null = leave macOS as-is) ---
        # Apple menu > System Preferences > Control Center > AirDrop Show a AirDrop
        # control in menu bar. 18 = Display icon in menu bar 24 = Hide icon in menu bar
        # Type: boolean
        AirDrop = null;
        # Apple menu > System Preferences > Control Center > Bluetooth Show a bluetooth
        # control in menu bar. 18 = Display icon in menu bar 24 = Hide icon in menu bar
        # Type: boolean
        Bluetooth = null;
        # Apple menu > System Preferences > Control Center > Display Show a Screen
        # Brightness control in menu bar. 18 = Display icon in menu bar 24 = Hide icon
        # in menu bar
        # Type: boolean
        Display = null;
        # Apple menu > System Preferences > Control Center > Focus Show a Focus control
        # in menu bar. 18 = Display icon in menu bar 24 = Hide icon in menu bar
        # Type: boolean
        FocusModes = null;
        # Apple menu > System Preferences > Control Center > Now Playing Show a Now
        # Playing control in menu bar. 18 = Display icon in menu bar 24 = Hide icon in
        # menu bar
        # Type: boolean
        NowPlaying = null;
        # Apple menu > System Preferences > Control Center > Sound Show a sound control
        # in menu bar . 18 = Display icon in menu bar 24 = Hide icon in menu bar
        # Type: boolean
        Sound = null;
      };

      # Menu bar clock: keep the date and 24-hour time, drop the seconds.
      menuExtraClock = {
        ShowSeconds = false;

        # --- not managed (null = leave macOS as-is) ---
        # When enabled, the clock indicator (which by default is the colon) will flash
        # on and off each second.
        # Type: boolean
        FlashDateSeparators = null;
        # Show an analog clock instead of a digital one.
        # Type: boolean
        IsAnalog = null;
        # Show a 24-hour clock, instead of a 12-hour clock.
        # Type: boolean
        Show24Hour = null;
        # Show the AM/PM label. Useful if Show24Hour is false.
        # Type: boolean
        ShowAMPM = null;
        # Show the full date. 0 = When space allows 1 = Always 2 = Never
        # Type: one of 0, 1, 2
        ShowDate = null;
        # Show the day of the month.
        # Type: boolean
        ShowDayOfMonth = null;
        # Show the day of the week.
        # Type: boolean
        ShowDayOfWeek = null;
      };

      screencapture = {
        location = "~/Desktop";
        type = "png";
        disable-shadow = true;

        # --- not managed (null = leave macOS as-is) ---
        # Include date and time in screenshot filenames. The default is true.
        # Screenshot 2024-01-09 at 13.27.20.png would be an example for true.
        # Screenshot.png Screenshot 1.png would be an example for false.
        # Type: boolean
        include-date = null;
        # Remember the selection window of the last screencapture. The default is true.
        # Type: boolean
        save-selections = null;
        # Show thumbnail after screencapture before writing to file. The default is
        # true.
        # Type: boolean
        show-thumbnail = null;
        # Target to which screencapture should save screenshot to. The default is
        # "file". Valid values include: * `file`: Saves as a file in location specified
        # by `system.defaults.screencapture.location` * `clipboard`: Saves screenshot
        # to clipboard * `preview`: Opens screenshot in Preview app * `mail` *
        # `messages`
        # Type: one of "file", "clipboard", "preview", "mail", "messages"
        target = null;
      };

      screensaver = {
        askForPassword = true;
        askForPasswordDelay = 0;
      };

      spaces = {
        spans-displays = false;
      };

      WindowManager = {
        EnableStandardClickToShowDesktop = false;
        StandardHideDesktopIcons = false;
        HideDesktop = false;
        StageManagerHideWidgets = false;
        StandardHideWidgets = false;

        # --- not managed (null = leave macOS as-is) ---
        # Grouping strategy when showing windows from an application. false means "One
        # at a time" true means "All at once"
        # Type: boolean
        AppWindowGroupingBehavior = null;
        # Auto hide stage strip showing recent apps. Default is false.
        # Type: boolean
        AutoHide = null;
        # Enable window margins when tiling windows. The default is true.
        # Type: boolean
        EnableTiledWindowMargins = null;
        # Enable dragging windows to screen edges to tile them. The default is true.
        # Type: boolean
        EnableTilingByEdgeDrag = null;
        # Enable holding alt to tile windows. The default is true.
        # Type: boolean
        EnableTilingOptionAccelerator = null;
        # Enable dragging windows to the menu bar to fill the screen. The default is
        # true.
        # Type: boolean
        EnableTopTilingByEdgeDrag = null;
        # Enable Stage Manager Stage Manager arranges your recent windows into a single
        # strip for reduced clutter and quick access. Default is false.
        # Type: boolean
        GloballyEnabled = null;
      };

      universalaccess = {
        reduceMotion = false;
        reduceTransparency = true;

        # --- not managed (null = leave macOS as-is) ---
        # Use scroll gesture with the Ctrl (^) modifier key to zoom. The default is
        # false.
        # Type: boolean
        closeViewScrollWheelToggle = null;
        # Follow the keyboard focus while zoomed in. Without setting
        # `closeViewScrollWheelToggle` this has no effect. The default is false.
        # Type: boolean
        closeViewZoomFollowsFocus = null;
        # Set the size of cursor. 1 for normal, 4 for maximum. The default is 1.
        # Type: floating point number
        mouseDriverCursorSize = null;
      };

      loginwindow = {
        GuestEnabled = false;
        SHOWFULLNAME = true;

        # --- not managed (null = leave macOS as-is) ---
        # Disables the ability for a user to access the console by typing “>console”
        # for a username at the login window. Default is false.
        # Type: boolean
        DisableConsoleAccess = null;
        # Apple menu > System Settings > Lock Screen Hides the username and photo on
        # the login screen, showing only a password prompt. Default is false.
        # Type: boolean
        HideUserAvatarAndName = null;
        # Text to be shown on the login window. Default is "\\\\U03bb".
        # Type: string
        LoginwindowText = null;
        # Apple menu > System Preferences > Users and Groups > Login Options If set to
        # true, the Power Off menu item will be disabled when the user is logged in.
        # Default is false.
        # Type: boolean
        PowerOffDisabledWhileLoggedIn = null;
        # Apple menu > System Preferences > Users and Groups > Login Options Hides the
        # Restart button on the login screen. Default is false.
        # Type: boolean
        RestartDisabled = null;
        # Apple menu > System Preferences > Users and Groups > Login Options Disables
        # the “Restart” option when users are logged in. Default is false.
        # Type: boolean
        RestartDisabledWhileLoggedIn = null;
        # Apple menu > System Preferences > Users and Groups > Login Options Hides the
        # Shut Down button on the login screen. Default is false.
        # Type: boolean
        ShutDownDisabled = null;
        # Apple menu > System Preferences > Users and Groups > Login Options Disables
        # the "Shutdown" option when users are logged in. Default is false.
        # Type: boolean
        ShutDownDisabledWhileLoggedIn = null;
        # Apple menu > System Preferences > Users and Groups > Login Options Hides the
        # Sleep button on the login screen. Default is false.
        # Type: boolean
        SleepDisabled = null;
        # Apple menu > System Preferences > Users and Groups > Login Options Auto login
        # the supplied user on boot. Default is Off.
        # Type: string
        autoLoginUser = null;
      };

      # ===== Groups not managed yet (null = leave macOS as-is) =====

      ".GlobalPreferences" = {
        # Sets the mouse tracking speed. Found in the "Mouse" section of "System
        # Preferences". Set to -1.0 to disable mouse acceleration.
        # Type: floating point number
        "com.apple.mouse.scaling" = null;
        # Sets the system-wide alert sound. Found under "Sound Effects" in the "Sound"
        # section of "System Preferences". Look in "/System/Library/Sounds" for
        # possible candidates.
        # Type: absolute path
        "com.apple.sound.beep.sound" = null;
      };

      ActivityMonitor = {
        # Change the icon in the dock when running. * 0: Application Icon * 2: Network
        # Usage * 3: Disk Activity * 5: CPU Usage * 6: CPU History
        # Type: signed integer
        IconType = null;
        # Open the main window when opening Activity Monitor. Default is true.
        # Type: boolean
        OpenMainWindow = null;
        # Change which processes to show. * 100: All Processes * 101: All Processes,
        # Hierarchally * 102: My Processes * 103: System Processes * 104: Other User
        # Processes * 105: Active Processes * 106: Inactive Processes * 107: Windowed
        # Processes Default is 100.
        # Type: one of 100, 101, 102, 103, 104, 105, 106, 107
        ShowCategory = null;
        # Which column to sort the main activity page (such as "CPUUsage").
        # Type: string
        SortColumn = null;
        # The sort direction of the sort column (0 is decending).
        # Type: signed integer
        SortDirection = null;
      };

      LaunchServices = {
        # Whether to enable quarantine for downloaded applications. The default is
        # true.
        # Type: boolean
        LSQuarantine = null;
      };

      SoftwareUpdate = {
        # Automatically install Mac OS software updates. Defaults to false.
        # Type: boolean
        AutomaticallyInstallMacOSUpdates = null;
      };

      hitoolbox = {
        # Chooses what happens when you press the Fn key on the keyboard. A restart is
        # required for this setting to take effect. The default is unset ("Show Emoji &
        # Symbols").
        # Type: one of "Do Nothing", "Change Input Source", "Show Emoji & Symbols", "Start Dictation"
        AppleFnUsageType = null;
      };

      iCal = {
        # Show calendar list. The default is false. This requires restarting
        # `Calendar.app` to show.
        # Type: boolean
        CalendarSidebarShown = null;
        # Turn on time zone support. The default is false.
        # Type: boolean
        "TimeZone support enabled" = null;
        # Set the day to start week on in the Calendar. The default is "System
        # Setting". System Setting means inherit the value from Language & Region.
        # Type: one of "System Setting", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"
        "first day of week" = null;
      };

      magicmouse = {
        # "OneButton": any tap is a left click. "TwoButton": allow left- and
        # right-clicking.
        # Type: one of "OneButton", "TwoButton"
        MouseButtonMode = null;
      };

      smb = {
        # Hostname to use for NetBIOS.
        # Type: string
        NetBIOSName = null;
        # Hostname to use for sharing services.
        # Type: string
        ServerDescription = null;
      };

      # Raw `defaults write` for system-wide (root) domains; same shape as CustomUserPreferences.
      CustomSystemPreferences = {};

      # Keys without a typed nix-darwin option.
      CustomUserPreferences = {
        NSGlobalDomain = {
          AppleSpacesSwitchOnActivate = true;
          WebKitDeveloperExtras = true;
        };
        "com.apple.WindowManager".AnimationSpeed = 5;
        # macOS 26/27 lengthened the Space-switch slide and ships no duration key
        # for it: `workspaces-swoosh-animation-off` and
        # `expose-animation-duration` no longer exist in the Dock binary, and the
        # slide is a spring whose length is not exposed as a preference. The one
        # working key is this one — it stops the Dock animating the switch at
        # all. Trade-off: Dock-icon-follow stops working, including clicking an
        # app icon to jump to the Space holding its windows (see
        # AppleSpacesSwitchOnActivate above). Remove this line to restore both.
        "com.apple.dock".workspaces-auto-swoosh = false;
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };
        "com.apple.AdLib".allowApplePersonalizedAdvertising = false;
        "com.apple.ImageCapture".disableHotPlug = true;
        "com.apple.TimeMachine".DoNotOfferNewDisksForBackup = true;
        "com.apple.Safari" = {
          IncludeDevelopMenu = true;
          WebKitDeveloperExtras = true;
          IncludeInternalDebugMenu = true;
        };
      };
    };

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = false;
      remapCapsLockToEscape = true;
      swapLeftCommandAndLeftAlt = false;
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  programs.zsh.enable = true;
  environment.shells = [pkgs.zsh];

  time.timeZone = "Asia/Kathmandu";
}
