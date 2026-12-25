unit tyfpcode.app.preferences;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, tyfpcode.core.options, tyfpcode.core.settings;

const
  PageAppearance = 'appearance';
  PageDisplay = 'display';
  PageTyping = 'typing';
  PageFiles = 'files';
  PageHints = 'hints';
  PageBuild = 'build';
  PageDebugger = 'debugger';
  PageDesigner = 'designer';
  PageTerminal = 'terminal';
  PageKeyboard = 'keyboard';

  PrefTheme = 'appearance.theme';
  PrefAnimations = 'appearance.animations';
  PrefMenuIcons = 'appearance.menu-icons';
  PrefFont = 'editor.font';
  PrefFontSize = 'editor.font-size';
  PrefLineSpacing = 'editor.line-spacing';
  PrefLineNumbers = 'editor.line-numbers';
  PrefCurrentLine = 'editor.current-line';
  PrefWhiteSpace = 'editor.white-space';
  PrefIndentGuides = 'editor.indent-guides';
  PrefMargin = 'editor.margin';
  PrefWrap = 'editor.wrap';
  PrefMinimap = 'editor.minimap';
  PrefFolding = 'editor.folding';
  PrefLigatures = 'editor.ligatures';
  PrefCaretBlink = 'editor.caret-blink';
  PrefScrollPastEnd = 'editor.scroll-past-end';
  PrefTabSize = 'editor.tab-size';
  PrefTabSpaces = 'editor.tab-spaces';
  PrefAutoIndent = 'editor.auto-indent';
  PrefPairs = 'editor.pairs';
  PrefCopyLine = 'editor.copy-line';
  PrefWheelZoom = 'editor.wheel-zoom';
  PrefTrimSpaces = 'files.trim-spaces';
  PrefFinalLineEnd = 'files.final-line-end';
  PrefAutoSave = 'files.auto-save';
  PrefAutoSaveDelay = 'files.auto-save-delay';
  PrefAutoReload = 'files.auto-reload';
  PrefEncoding = 'files.encoding';
  PrefRestoreSession = 'files.restore-session';
  PrefHintCompletion = 'hints.completion';
  PrefHintLetters = 'hints.completion-letters';
  PrefHintDelay = 'hints.completion-delay';
  PrefHintKeywords = 'hints.keywords';
  PrefHintSnippets = 'hints.snippets';
  PrefHintBrackets = 'hints.brackets';
  PrefHintEnter = 'hints.enter-accepts';
  PrefHintParameters = 'hints.parameters';
  PrefHintInfo = 'hints.quick-info';
  PrefHintInfoDelay = 'hints.quick-info-delay';
  PrefHintSyntax = 'hints.syntax';
  PrefHintSyntaxDelay = 'hints.syntax-delay';
  PrefBuildFirst = 'run.build-first';
  PrefShowOutput = 'build.show-output';
  PrefDebugExceptions = 'debug.stop-on-exceptions';
  PrefDebugIgnored = 'debug.ignored-exceptions';
  PrefDebugReads = 'debug.read-properties';
  PrefLazarusFolder = 'build.lazarus-folder';
  LazbuildProgram = {$IFDEF WINDOWS}'lazbuild.exe'{$ELSE}'lazbuild'{$ENDIF};
  PrefConfigFolder = 'build.config-folder';
  PrefCrossCompilers = UserSettingsCrossCompilersKey;
  PrefProjectsFolder = UserSettingsProjectsFolderKey;
  PrefDesignGrid = 'designer.grid';
  PrefDesignGridSize = 'designer.grid-size';
  PrefDesignSnapGrid = 'designer.snap-grid';
  PrefDesignSnapGuides = 'designer.snap-guides';
  PrefDesignIcons = 'designer.icons';
  PrefShell = 'terminal.shell';

  ThemeDark = 'dark';
  ThemeLight = 'light';
  AnimateAsSystem = 'system';
  AnimateAlways = 'on';
  AnimateNever = 'off';
  LineNumbersAll = 'all';
  LineNumbersFifth = 'fifth';
  LineNumbersTenth = 'tenth';
  LineNumbersNone = 'none';
  WhiteSpaceNone = 'none';
  WhiteSpaceSelection = 'selection';
  WhiteSpaceTrailing = 'trailing';
  WhiteSpaceAll = 'all';
  WrapOff = 'off';
  WrapAtWindow = 'window';
  WrapAtMargin = 'margin';
  AutoSaveOff = 'off';
  AutoSaveDelayed = 'delay';
  AutoSaveOnLeave = 'leave';
  EncodingAsSystem = 'system';
  QuietExceptions: array[0..2] of string = ('EAbort', 'ECodetoolError',
    'EFOpenError');

type
  TTyPreferenceEvent = procedure(const AId: string) of object;

  TTyPreferences = class(TInterfacedObject, ITyOptionStore)
  private
    FBook: TTyOptionBook;
    FOnChange: TTyPreferenceEvent;
    FRevision: Integer;
    FSettings: TTyUserSettings;
    function DesignPart(const AId: string): Integer;
    function OptionOf(const AId: string): TTyOption;
    function ReadDesign(APart: Integer; const ADefault: string): string;
    function Stored(const AOption: TTyOption): string;
    procedure Describe(const AShells: array of string);
    procedure DescribeEncodings;
    procedure Store(const AOption: TTyOption; const AValue: string);
    procedure WriteDesign(APart: Integer; const AValue: string);
  public
    constructor Create(ASettings: TTyUserSettings;
      const AShells: array of string);
    destructor Destroy; override;
    function Pages: TTyOptionPages;
    function Options: TTyOptions;
    function Value(const AId: string): string;
    function Flag(const AId: string): Boolean;
    function Number(const AId: string): Integer;
    function IsDefault(const AId: string): Boolean;
    function Remark(const AId: string): string;
    function SetValue(const AId, AValue: string;
      out AReason: string): Boolean;
    procedure Put(const AId, AValue: string);
    procedure Toggle(const AId: string);
    procedure Reset(const AId: string);
    function Revision: Integer;
    procedure Reread;
    function Snapshot: TStringArray;
    procedure PutBack(const AKept: TStringArray);
    property OnChange: TTyPreferenceEvent read FOnChange write FOnChange;
  end;

resourcestring
  PageAppearanceTitle = 'Appearance';
  PageDisplayTitle = 'Editor Display';
  PageTypingTitle = 'Editor Typing';
  PageFilesTitle = 'Files';
  PageHintsTitle = 'Code Hints';
  PageBuildTitle = 'Build and Run';
  PageDebuggerTitle = 'Debugger';
  PageDesignerTitle = 'Designer';
  PageTerminalTitle = 'Terminal';
  PageKeyboardTitle = 'Keyboard';

  PrefThemeTitle = 'Theme';
  PrefThemeDetail = 'The colours of the window and of the editors.';
  ChoiceThemeDark = 'Dark';
  ChoiceThemeLight = 'Light';
  PrefAnimationsTitle = 'Animations';
  PrefAnimationsDetail = 'Whether menus, switches and tabs move when they ' +
    'change.';
  ChoiceAnimateSystem = 'As the system does';
  ChoiceAnimateAlways = 'Always';
  ChoiceAnimateNever = 'Never';
  PrefMenuIconsTitle = 'Icons in menus';
  PrefMenuIconsDetail = 'Shows a picture beside the entries that have one.';

  PrefFontTitle = 'Font';
  PrefFontDetail = 'The font of the code editors. Only fonts whose letters ' +
    'are equally wide are offered.';
  PrefFontSizeTitle = 'Font size';
  PrefFontSizeDetail = 'In points. Zoom In and Zoom Out change it for the ' +
    'moment.';
  PrefLineSpacingTitle = 'Space between lines';
  PrefLineSpacingDetail = 'In pixels.';
  PrefLineNumbersTitle = 'Line numbers';
  PrefLineNumbersDetail = 'Which lines show their number.';
  ChoiceEveryLine = 'Every line';
  ChoiceEveryFifth = 'Every fifth line';
  ChoiceEveryTenth = 'Every tenth line';
  ChoiceNoLine = 'None';
  PrefCurrentLineTitle = 'Mark the current line';
  PrefCurrentLineDetail = 'Draws the line of the caret on a background of ' +
    'its own.';
  PrefWhiteSpaceTitle = 'Show blanks and tabs';
  PrefWhiteSpaceDetail = 'Draws a sign where the text has a blank or a tab.';
  ChoiceBlanksNever = 'Never';
  ChoiceBlanksSelected = 'In the selection';
  ChoiceBlanksTrailing = 'At the end of a line';
  ChoiceBlanksAlways = 'Always';
  PrefIndentGuidesTitle = 'Indent guides';
  PrefIndentGuidesDetail = 'Draws a line at each level of indentation.';
  PrefMarginTitle = 'Right margin';
  PrefMarginDetail = 'The column where a line is drawn, 0 for none.';
  PrefWrapTitle = 'Wrap long lines';
  PrefWrapDetail = 'Shows a long line on several rows. The file is not ' +
    'changed.';
  ChoiceWrapOff = 'Off';
  ChoiceWrapWindow = 'At the edge of the editor';
  ChoiceWrapMargin = 'At the right margin';
  PrefFoldingTitle = 'Folding';
  PrefFoldingDetail = 'Shows signs beside the text that fold routines, ' +
    'classes and blocks.';
  PrefMinimapTitle = 'Minimap';
  PrefMinimapDetail = 'Shows the whole file in small at the right.';
  PrefLigaturesTitle = 'Ligatures';
  PrefLigaturesDetail = 'Draws signs such as := as one where the font has ' +
    'them. Drawing takes longer.';
  PrefCaretBlinkTitle = 'Blinking caret';
  PrefScrollPastEndTitle = 'Scroll past the end';
  PrefScrollPastEndDetail = 'The last line can be scrolled up to the top.';

  PrefTabSizeTitle = 'Tab size';
  PrefTabSizeDetail = 'How many columns a tab and one level of indentation ' +
    'take.';
  PrefTabSpacesTitle = 'Insert blanks for tabs';
  PrefTabSpacesDetail = 'The Tab key types blanks. Makefiles always get a ' +
    'tab.';
  PrefAutoIndentTitle = 'Indent a new line like the one before';
  PrefPairsTitle = 'Close brackets';
  PrefPairsDetail = 'Typing an opening bracket adds the closing one.';
  PrefCopyLineTitle = 'Copy a line without a selection';
  PrefCopyLineDetail = 'Copy and Cut take the whole line when nothing is ' +
    'selected.';
  PrefWheelZoomTitle = 'Zoom with Ctrl and the wheel';

  PrefTrimSpacesTitle = 'Remove blanks at the end of lines';
  PrefTrimSpacesDetail = 'When a file is saved.';
  PrefFinalLineEndTitle = 'End the last line';
  PrefFinalLineEndDetail = 'Adds a line end to the last line when a file is ' +
    'saved without one.';
  PrefAutoSaveTitle = 'Save by itself';
  PrefAutoSaveDetail = 'Writes changed files without being asked.';
  ChoiceAutoSaveOff = 'Never';
  ChoiceAutoSaveDelayed = 'After a pause';
  ChoiceAutoSaveLeave = 'When the editor loses the focus';
  PrefAutoSaveDelayTitle = 'Pause before saving';
  PrefAutoSaveDelayDetail = 'In milliseconds after the last change.';
  PrefEncodingTitle = 'Encoding of files that are not UTF-8';
  PrefEncodingDetail = 'How such a file is read when it has no mark. The ' +
    'status bar changes it for one file.';
  ChoiceEncodingSystemFormat = 'As the system does (%s)';
  PrefAutoReloadTitle = 'Reload files changed on disk';
  PrefAutoReloadDetail = 'Shows the new text at once when the file has no ' +
    'changes of yours. Otherwise you are always asked.';
  PrefRestoreSessionTitle = 'Reopen the last session';
  PrefRestoreSessionDetail = 'Opening a folder or project brings back the ' +
    'files that were open in it.';

  PrefHintCompletionTitle = 'Offer names while typing';
  PrefHintCompletionDetail = 'Opens the list by itself after letters and ' +
    'after a dot. Suggest in the Edit menu opens it at any time.';
  PrefHintLettersTitle = 'Letters before the list opens';
  PrefHintDelayTitle = 'Pause before the list opens';
  PrefHintDelayDetail = 'In milliseconds after the last key.';
  PrefHintKeywordsTitle = 'Offer keywords';
  PrefHintSnippetsTitle = 'Offer snippets';
  PrefHintSnippetsDetail = 'Texts with places to fill in, such as a loop ' +
    'with its begin and end.';
  PrefHintBracketsTitle = 'Add brackets after a routine';
  PrefHintBracketsDetail = 'When the routine takes parameters. The caret ' +
    'goes between them.';
  PrefHintEnterTitle = 'Enter accepts the chosen name';
  PrefHintEnterDetail = 'When off, only Tab does until you move in the ' +
    'list.';
  PrefHintParametersTitle = 'Show the parameters of a call';
  PrefHintParametersDetail = 'After an opening bracket and a comma.';
  PrefHintInfoTitle = 'Explain the name under the mouse';
  PrefHintInfoDetail = 'Shows its declaration and comment, or its value ' +
    'while a program is stopped in the debugger.';
  PrefHintInfoDelayTitle = 'Pause before it is explained';
  PrefHintInfoDelayDetail = 'In milliseconds the mouse rests.';
  PrefHintSyntaxTitle = 'Check the syntax while typing';
  PrefHintSyntaxDetail = 'Underlines the place where the unit cannot be ' +
    'read further. The compiler has the last word.';
  PrefHintSyntaxDelayTitle = 'Pause before the check';
  PrefHintSyntaxDelayDetail = 'In milliseconds after the last change.';

  PrefBuildFirstTitle = 'Build before running';
  PrefBuildFirstDetail = 'Run and Debug build first when a source changed ' +
    'since the last build.';
  PrefDebugExceptionsTitle = 'Stop on exceptions';
  PrefDebugExceptionsDetail = 'The program stops where an exception is ' +
    'raised, also when it is handled.';
  PrefDebugReadsTitle = 'Read properties through their functions';
  PrefDebugReadsDetail = 'Opening Properties in the debugger and ' +
    'watching a property calls the function that reads it, at each stop. ' +
    'Without it, a click on the line does.';
  PrefDebugIgnoredTitle = 'Exceptions that do not stop';
  PrefDebugIgnoredDetail = 'One class in a line. Its descendants do not ' +
    'stop either.';
  PrefShowOutputTitle = 'Show the output of a build';
  PrefShowOutputDetail = 'Opens the Output page when a build starts. A ' +
    'build that fails always shows its problems.';
  PrefLazarusFolderUnused = '(not used: there is no lazbuild in it)';
  PrefLazarusFolderTitle = 'Lazarus folder';
  PrefLazarusFolderDetail = 'The folder with lazbuild. When empty, it is ' +
    'looked for in the usual places.';
  PrefConfigFolderTitle = 'Configuration folder of Lazarus';
  PrefConfigFolderDetail = 'Where Lazarus keeps its packages and settings. ' +
    'When empty, the one Lazarus itself uses.';
  PrefCrossCompilersTitle = 'Compilers for other platforms';
  PrefCrossCompilersDetail = 'The programs of the compilers. Add Cross ' +
    'Compiler in the Project menu finds them in a folder.';
  PrefProjectsFolderTitle = 'Folder of new projects';
  PrefProjectsFolderDetail = 'Where a new project gets its folder. When ' +
    'empty, TyFPCodeProjects in your own folder.';

  PrefDesignGridTitle = 'Show the grid';
  PrefDesignGridSizeTitle = 'Grid size';
  PrefDesignGridSizeDetail = 'In pixels of the form.';
  PrefDesignSnapGridTitle = 'Snap to the grid';
  PrefDesignSnapGuidesTitle = 'Snap to other controls';
  PrefDesignSnapGuidesDetail = 'Shows guide lines while a control is moved ' +
    'and stops at them.';
  PrefDesignIconsTitle = 'Show components without a window';
  PrefDesignIconsDetail = 'Draws menus, timers and the like on the form.';

  PrefShellTitle = 'Shell';
  PrefShellDetail = 'What a new terminal starts.';

implementation

uses
  tyfpcode.core.encodings;

const
  StoredListBreak = ';';
  DesignPartBreak = ',';
  DesignPartIds: array[0..6] of string = (PrefDesignGrid,
    PrefDesignSnapGrid, PrefDesignSnapGuides, PrefDesignGridSize, '', '',
    PrefDesignIcons);
  DesignPartDefaults: array[0..6] of string = ('1', '1', '1', '8', '0',
    '0', '1');

constructor TTyPreferences.Create(ASettings: TTyUserSettings;
  const AShells: array of string);
begin
  inherited Create;
  FSettings := ASettings;
  FBook := TTyOptionBook.Create;
  Describe(AShells);
end;

destructor TTyPreferences.Destroy;
begin
  FBook.Free;
  inherited Destroy;
end;

procedure TTyPreferences.DescribeEncodings;
var
  Choices, Titles: TStringArray;
  Coding: TTyTextCoding;
begin
  Choices := [EncodingAsSystem];
  Titles := [Format(ChoiceEncodingSystemFormat,
    [CodingTitle(TextCoding(teCodePage, SystemCodePage))])];
  for Coding in OfferedCodings do
    if Coding.Encoding = teCodePage then
    begin
      Insert(CodingId(Coding), Choices, Length(Choices));
      Insert(CodingTitle(Coding), Titles, Length(Titles));
    end;
  FBook.Choice(PrefEncoding, PrefEncodingTitle, PrefEncodingDetail,
    EncodingAsSystem, Choices, Titles);
end;

procedure TTyPreferences.Describe(const AShells: array of string);
begin
  FBook.Page(PageAppearance, PageAppearanceTitle, 'palette');
  FBook.Choice(PrefTheme, PrefThemeTitle, PrefThemeDetail, ThemeDark,
    [ThemeDark, ThemeLight], [ChoiceThemeDark, ChoiceThemeLight]);
  FBook.Choice(PrefAnimations, PrefAnimationsTitle, PrefAnimationsDetail,
    AnimateAsSystem, [AnimateAsSystem, AnimateAlways, AnimateNever],
    [ChoiceAnimateSystem, ChoiceAnimateAlways, ChoiceAnimateNever]);
  FBook.Switch(PrefMenuIcons, PrefMenuIconsTitle, PrefMenuIconsDetail,
    True);

  FBook.Page(PageDisplay, PageDisplayTitle, 'type');
  FBook.Font(PrefFont, PrefFontTitle, PrefFontDetail, 'Consolas');
  FBook.Number(PrefFontSize, PrefFontSizeTitle, PrefFontSizeDetail, 10, 6,
    48);
  FBook.Choice(PrefLineNumbers, PrefLineNumbersTitle,
    PrefLineNumbersDetail, LineNumbersFifth, [LineNumbersAll,
    LineNumbersFifth, LineNumbersTenth, LineNumbersNone],
    [ChoiceEveryLine, ChoiceEveryFifth, ChoiceEveryTenth, ChoiceNoLine]);
  FBook.Number(PrefLineSpacing, PrefLineSpacingTitle,
    PrefLineSpacingDetail, 1, 0, 20);
  FBook.Choice(PrefWhiteSpace, PrefWhiteSpaceTitle, PrefWhiteSpaceDetail,
    WhiteSpaceNone, [WhiteSpaceNone, WhiteSpaceSelection,
    WhiteSpaceTrailing, WhiteSpaceAll], [ChoiceBlanksNever,
    ChoiceBlanksSelected, ChoiceBlanksTrailing, ChoiceBlanksAlways]);
  FBook.Choice(PrefWrap, PrefWrapTitle, PrefWrapDetail, WrapOff,
    [WrapOff, WrapAtWindow, WrapAtMargin],
    [ChoiceWrapOff, ChoiceWrapWindow, ChoiceWrapMargin]);
  FBook.Number(PrefMargin, PrefMarginTitle, PrefMarginDetail, 0, 0, 500);
  FBook.Switch(PrefCurrentLine, PrefCurrentLineTitle,
    PrefCurrentLineDetail, False);
  FBook.Switch(PrefIndentGuides, PrefIndentGuidesTitle,
    PrefIndentGuidesDetail, True);
  FBook.Switch(PrefFolding, PrefFoldingTitle, PrefFoldingDetail, True);
  FBook.Switch(PrefMinimap, PrefMinimapTitle, PrefMinimapDetail, False);
  FBook.Switch(PrefLigatures, PrefLigaturesTitle, PrefLigaturesDetail,
    False);
  FBook.Switch(PrefCaretBlink, PrefCaretBlinkTitle, '', True);
  FBook.Switch(PrefScrollPastEnd, PrefScrollPastEndTitle,
    PrefScrollPastEndDetail, False);

  FBook.Page(PageTyping, PageTypingTitle, 'text-cursor-input');
  FBook.Number(PrefTabSize, PrefTabSizeTitle, PrefTabSizeDetail, 2, 1, 16);
  FBook.Switch(PrefTabSpaces, PrefTabSpacesTitle, PrefTabSpacesDetail,
    True);
  FBook.Switch(PrefAutoIndent, PrefAutoIndentTitle, '', True);
  FBook.Switch(PrefPairs, PrefPairsTitle, PrefPairsDetail, True);
  FBook.Switch(PrefCopyLine, PrefCopyLineTitle, PrefCopyLineDetail, True);
  FBook.Switch(PrefWheelZoom, PrefWheelZoomTitle, '', True);

  FBook.Page(PageFiles, PageFilesTitle, 'file-text');
  FBook.Choice(PrefAutoSave, PrefAutoSaveTitle, PrefAutoSaveDetail,
    AutoSaveOff, [AutoSaveOff, AutoSaveDelayed, AutoSaveOnLeave],
    [ChoiceAutoSaveOff, ChoiceAutoSaveDelayed, ChoiceAutoSaveLeave]);
  FBook.Number(PrefAutoSaveDelay, PrefAutoSaveDelayTitle,
    PrefAutoSaveDelayDetail, 1000, 200, 60000);
  DescribeEncodings;
  FBook.Switch(PrefTrimSpaces, PrefTrimSpacesTitle, PrefTrimSpacesDetail,
    False);
  FBook.Switch(PrefFinalLineEnd, PrefFinalLineEndTitle,
    PrefFinalLineEndDetail, False);
  FBook.Switch(PrefAutoReload, PrefAutoReloadTitle, PrefAutoReloadDetail,
    False);
  FBook.Switch(PrefRestoreSession, PrefRestoreSessionTitle,
    PrefRestoreSessionDetail, True);

  FBook.Page(PageHints, PageHintsTitle, 'lightbulb');
  FBook.Switch(PrefHintCompletion, PrefHintCompletionTitle,
    PrefHintCompletionDetail, True);
  FBook.Switch(PrefHintKeywords, PrefHintKeywordsTitle, '', True);
  FBook.Switch(PrefHintSnippets, PrefHintSnippetsTitle,
    PrefHintSnippetsDetail, True);
  FBook.Switch(PrefHintBrackets, PrefHintBracketsTitle,
    PrefHintBracketsDetail, True);
  FBook.Switch(PrefHintEnter, PrefHintEnterTitle, PrefHintEnterDetail,
    True);
  FBook.Switch(PrefHintParameters, PrefHintParametersTitle,
    PrefHintParametersDetail, True);
  FBook.Switch(PrefHintInfo, PrefHintInfoTitle, PrefHintInfoDetail, True);
  FBook.Switch(PrefHintSyntax, PrefHintSyntaxTitle, PrefHintSyntaxDetail,
    True);
  FBook.Number(PrefHintLetters, PrefHintLettersTitle, '', 1, 1, 9);
  FBook.Number(PrefHintDelay, PrefHintDelayTitle, PrefHintDelayDetail, 0,
    0, 5000);
  FBook.Number(PrefHintInfoDelay, PrefHintInfoDelayTitle,
    PrefHintInfoDelayDetail, 500, 100, 5000);
  FBook.Number(PrefHintSyntaxDelay, PrefHintSyntaxDelayTitle,
    PrefHintSyntaxDelayDetail, 1000, 200, 30000);

  FBook.Page(PageBuild, PageBuildTitle, 'hammer');
  FBook.Switch(PrefBuildFirst, PrefBuildFirstTitle, PrefBuildFirstDetail,
    True);
  FBook.Switch(PrefShowOutput, PrefShowOutputTitle, PrefShowOutputDetail,
    False);
  FBook.Folder(PrefLazarusFolder, PrefLazarusFolderTitle,
    PrefLazarusFolderDetail);
  FBook.Folder(PrefConfigFolder, PrefConfigFolderTitle,
    PrefConfigFolderDetail);
  FBook.List(PrefCrossCompilers, PrefCrossCompilersTitle,
    PrefCrossCompilersDetail);
  FBook.Folder(PrefProjectsFolder, PrefProjectsFolderTitle,
    PrefProjectsFolderDetail);

  FBook.Page(PageDebugger, PageDebuggerTitle, 'bug');
  FBook.Switch(PrefDebugReads, PrefDebugReadsTitle, PrefDebugReadsDetail,
    True);
  FBook.Switch(PrefDebugExceptions, PrefDebugExceptionsTitle,
    PrefDebugExceptionsDetail, True);
  FBook.List(PrefDebugIgnored, PrefDebugIgnoredTitle,
    PrefDebugIgnoredDetail, JoinOptionList(QuietExceptions));

  FBook.Page(PageDesigner, PageDesignerTitle, 'app-window');
  FBook.Switch(PrefDesignGrid, PrefDesignGridTitle, '', True);
  FBook.Switch(PrefDesignSnapGrid, PrefDesignSnapGridTitle, '', True);
  FBook.Switch(PrefDesignSnapGuides, PrefDesignSnapGuidesTitle,
    PrefDesignSnapGuidesDetail, True);
  FBook.Switch(PrefDesignIcons, PrefDesignIconsTitle,
    PrefDesignIconsDetail, True);
  FBook.Number(PrefDesignGridSize, PrefDesignGridSizeTitle,
    PrefDesignGridSizeDetail, 8, 2, 100);

  if Length(AShells) > 0 then
  begin
    FBook.Page(PageTerminal, PageTerminalTitle, 'square-terminal');
    FBook.Choice(PrefShell, PrefShellTitle, PrefShellDetail, AShells[0],
      AShells, AShells);
  end;

  FBook.Page(PageKeyboard, PageKeyboardTitle, 'keyboard');
end;

function TTyPreferences.Pages: TTyOptionPages;
begin
  Result := FBook.Pages;
end;

function TTyPreferences.Options: TTyOptions;
begin
  Result := FBook.Options;
end;

function TTyPreferences.OptionOf(const AId: string): TTyOption;
var
  Index: Integer;
begin
  Index := FBook.IndexOf(AId);
  if Index < 0 then
    raise EArgumentException.CreateFmt('There is no setting %s', [AId]);
  Result := FBook.Options[Index];
end;

function TTyPreferences.DesignPart(const AId: string): Integer;
begin
  for Result := 0 to High(DesignPartIds) do
    if DesignPartIds[Result] = AId then
      Exit;
  Result := -1;
end;

function TTyPreferences.ReadDesign(APart: Integer;
  const ADefault: string): string;
var
  Parts: TStringArray;
begin
  Result := ADefault;
  Parts := FSettings.DesignOptions.Split([DesignPartBreak]);
  if APart > High(Parts) then
    Exit;
  if APart = DesignPart(PrefDesignGridSize) then
    Result := Parts[APart]
  else
    Result := SwitchText(Parts[APart] <> '0');
end;

procedure TTyPreferences.WriteDesign(APart: Integer;
  const AValue: string);
var
  Index, Known: Integer;
  Parts: TStringArray;
begin
  Parts := FSettings.DesignOptions.Split([DesignPartBreak]);
  Known := Length(Parts);
  if (Known = 1) and (Parts[0] = '') then
    Known := 0;
  SetLength(Parts, Length(DesignPartIds));
  for Index := Known to High(Parts) do
    Parts[Index] := DesignPartDefaults[Index];
  if AValue = OptionOn then
    Parts[APart] := '1'
  else if AValue = OptionOff then
    Parts[APart] := '0'
  else
    Parts[APart] := AValue;
  FSettings.DesignOptions := string.Join(DesignPartBreak, Parts);
end;

function TTyPreferences.Stored(const AOption: TTyOption): string;
begin
  if DesignPart(AOption.Id) >= 0 then
    Exit(ReadDesign(DesignPart(AOption.Id), ''));
  Result := FSettings.Values[AOption.Id];
  if AOption.Kind in [okList, okFolderList] then
    Result := JoinOptionList(Result.Split([StoredListBreak]));
end;

procedure TTyPreferences.Store(const AOption: TTyOption;
  const AValue: string);
var
  Kept: string;
begin
  if DesignPart(AOption.Id) >= 0 then
  begin
    WriteDesign(DesignPart(AOption.Id), AValue);
    Exit;
  end;
  Kept := AValue;
  if Kept = AOption.Default then
    Kept := ''
  else if AOption.Kind in [okList, okFolderList] then
    Kept := string.Join(StoredListBreak, SplitOptionList(AValue));
  FSettings.Values[AOption.Id] := Kept;
end;

function TTyPreferences.Value(const AId: string): string;
var
  Option: TTyOption;
  Reason: string;
begin
  Option := OptionOf(AId);
  Result := Stored(Option);
  if (Result = '') or ((Option.Kind in [okSwitch, okNumber, okChoice]) and
    not CheckOption(Option, Result, Reason)) then
    Result := Option.Default;
end;

function TTyPreferences.Flag(const AId: string): Boolean;
begin
  Result := Value(AId) = OptionOn;
end;

function TTyPreferences.Number(const AId: string): Integer;
begin
  Result := StrToIntDef(Value(AId), 0);
end;

function TTyPreferences.IsDefault(const AId: string): Boolean;
begin
  Result := Value(AId) = OptionOf(AId).Default;
end;

function TTyPreferences.Remark(const AId: string): string;
begin
  Result := '';
  if (AId = PrefLazarusFolder) and (Value(AId) <> '') and
    not FileExists(IncludeTrailingPathDelimiter(Value(AId)) +
    LazbuildProgram) then
    Result := PrefLazarusFolderUnused;
end;

function TTyPreferences.SetValue(const AId, AValue: string;
  out AReason: string): Boolean;
var
  Option: TTyOption;
begin
  Option := OptionOf(AId);
  Result := CheckOption(Option, AValue, AReason);
  if not Result or (AValue = Value(AId)) then
    Exit;
  Store(Option, AValue);
  Inc(FRevision);
  if Assigned(FOnChange) then
    FOnChange(AId);
end;

procedure TTyPreferences.Put(const AId, AValue: string);
var
  Reason: string;
begin
  if not SetValue(AId, AValue, Reason) then
    raise EArgumentException.Create(AId + ': ' + Reason);
end;

procedure TTyPreferences.Toggle(const AId: string);
begin
  Put(AId, SwitchText(not Flag(AId)));
end;

procedure TTyPreferences.Reset(const AId: string);
begin
  Put(AId, OptionOf(AId).Default);
end;

function TTyPreferences.Revision: Integer;
begin
  Result := FRevision;
end;

function TTyPreferences.Snapshot: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, Length(FBook.Options));
  for Index := 0 to High(Result) do
    Result[Index] := Value(FBook.Options[Index].Id);
end;

procedure TTyPreferences.PutBack(const AKept: TStringArray);
var
  Index: Integer;
begin
  for Index := 0 to High(AKept) do
    if Value(FBook.Options[Index].Id) <> AKept[Index] then
    begin
      Store(FBook.Options[Index], AKept[Index]);
      Inc(FRevision);
      if Assigned(FOnChange) then
        FOnChange(FBook.Options[Index].Id);
    end;
end;

procedure TTyPreferences.Reread;
begin
  Inc(FRevision);
end;

end.
