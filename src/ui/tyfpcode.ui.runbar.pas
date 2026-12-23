unit tyfpcode.ui.runbar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Menus, tyControls.Frame,
  tyControls.DropButtons, tyControls.GlyphButtons, tyControls.Menu,
  tyfpcode.build.platforms, tyfpcode.ui.theme;

type
  TTyRunCommand = (trcBuild, trcRun, trcDebug, trcStop, trcAddCompiler);

  TTyRunFacts = record
    HasProject: Boolean;
    Modes: TStringArray;
    ActiveMode: string;
    Platforms: TTyPlatforms;
    ActivePlatform: TTyPlatform;
    CanBuild: Boolean;
    CanLaunch: Boolean;
    CanStop: Boolean;
    Obstacle: string;
    Paused: Boolean;
    Debugging: Boolean;
  end;

  TTyRunCommandEvent = procedure(Sender: TObject;
    ACommand: TTyRunCommand) of object;
  TTyRunChoiceEvent = procedure(Sender: TObject;
    const AName: string) of object;

  TTyRunBarFrame = class(TTyFrame)
    ModeButton: TTyMenuButton;
    PlatformButton: TTyMenuButton;
    BuildButton: TTySpeedButton;
    ProgramRunButton: TTySpeedButton;
    DebugButton: TTySpeedButton;
    ProgramStopButton: TTySpeedButton;
    ModeMenu: TTyPopupMenu;
    PlatformMenu: TTyPopupMenu;
    procedure BuildButtonClick(Sender: TObject);
    procedure DebugButtonClick(Sender: TObject);
    procedure ModeButtonDropDown(Sender: TObject);
    procedure PlatformButtonDropDown(Sender: TObject);
    procedure RunButtonClick(Sender: TObject);
    procedure StopButtonClick(Sender: TObject);
  private
    FFacts: TTyRunFacts;
    FInkOf: TTyProductTheme;
    FOnChooseMode: TTyRunChoiceEvent;
    FOnChoosePlatform: TTyRunChoiceEvent;
    FOnCommand: TTyRunCommandEvent;
    FRoom: Integer;
    procedure AddChoice(AMenu: TTyPopupMenu; const ACaption: string;
      ACurrent: Boolean; AOnClick: TNotifyEvent);
    procedure Arrange;
    procedure Ask(ACommand: TTyRunCommand);
    procedure HandleAddCompiler(Sender: TObject);
    procedure HandleModeClick(Sender: TObject);
    procedure HandlePlatformClick(Sender: TObject);
    procedure Put(AControl: TControl; AEnabled: Boolean);
    procedure TakeInk;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Fit(ARoom: Integer);
    procedure Display(const AFacts: TTyRunFacts);
    property OnChooseMode: TTyRunChoiceEvent read FOnChooseMode
      write FOnChooseMode;
    property OnChoosePlatform: TTyRunChoiceEvent read FOnChoosePlatform
      write FOnChoosePlatform;
    property OnCommand: TTyRunCommandEvent read FOnCommand write FOnCommand;
  end;

implementation

{$R *.lfm}

uses
  tyControls.ColorMath, tyControls.Icons.Lucide;

const
  ButtonGap = 2;

resourcestring
  RunHint = 'Run (F9)';
  ContinueHint = 'Continue (F9)';
  AddCompilerCaption = 'Add Cross Compiler...';

constructor TTyRunBarFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BuildButton.IconFont := TyLucideFont;
  ProgramRunButton.IconFont := TyLucideFont;
  DebugButton.IconFont := TyLucideFont;
  ProgramStopButton.IconFont := TyLucideFont;
  FRoom := MaxInt;
  TakeInk;
  Display(Default(TTyRunFacts));
end;

procedure TTyRunBarFrame.TakeInk;
begin
  FInkOf := ActiveProductTheme;
  ProgramRunButton.GlyphColor := TyColorFromLCL(ThemeTokenColor('--run-ink'), 255);
  DebugButton.GlyphColor := ProgramRunButton.GlyphColor;
  ProgramStopButton.GlyphColor := TyColorFromLCL(ThemeTokenColor('--stop-ink'),
    255);
end;

procedure TTyRunBarFrame.Put(AControl: TControl; AEnabled: Boolean);
begin
  if AControl.Enabled <> AEnabled then
    AControl.Enabled := AEnabled;
end;

procedure TTyRunBarFrame.Display(const AFacts: TTyRunFacts);
var
  Caption_, Hint_: string;
begin
  FFacts := AFacts;
  if FInkOf <> ActiveProductTheme then
    TakeInk;
  if ModeButton.Caption <> AFacts.ActiveMode then
    ModeButton.Caption := AFacts.ActiveMode;
  Caption_ := AFacts.ActivePlatform.Caption;
  if PlatformButton.Caption <> Caption_ then
    PlatformButton.Caption := Caption_;
  Hint_ := RunHint;
  if AFacts.Paused then
    Hint_ := ContinueHint
  else if AFacts.Obstacle <> '' then
    Hint_ := AFacts.Obstacle;
  if ProgramRunButton.Hint <> Hint_ then
    ProgramRunButton.Hint := Hint_;
  Put(BuildButton, AFacts.CanBuild);
  Put(ProgramRunButton, AFacts.CanLaunch or AFacts.Paused);
  Put(DebugButton, AFacts.CanLaunch and not AFacts.Debugging);
  Put(ProgramStopButton, AFacts.CanStop);
  Arrange;
end;

procedure TTyRunBarFrame.Fit(ARoom: Integer);
begin
  FRoom := ARoom;
  Arrange;
end;

procedure TTyRunBarFrame.Arrange;
var
  Fixed, Gap, Wanted, WithMode, WithPlatform: Integer;

  function Taken(AControl: TControl): Integer;
  begin
    Result := AControl.Width + Gap;
  end;

  procedure Place(AControl: TControl);
  begin
    if not AControl.Visible then
      Exit;
    AControl.SetBounds(Wanted, (ClientHeight - AControl.Height) div 2,
      AControl.Width, AControl.Height);
    Inc(Wanted, Taken(AControl));
  end;

begin
  Gap := Scale96ToFont(ButtonGap);
  Fixed := Taken(BuildButton) + Taken(ProgramRunButton) + Taken(DebugButton) +
    Taken(ProgramStopButton);
  WithMode := Fixed + Taken(ModeButton);
  WithPlatform := WithMode + Taken(PlatformButton);
  DisableAlign;
  try
    ModeButton.Visible := FFacts.HasProject and (FFacts.ActiveMode <> '') and
      (WithMode <= FRoom);
    PlatformButton.Visible := FFacts.HasProject and
      (FFacts.ActivePlatform.Os <> '') and (WithPlatform <= FRoom);
    Wanted := 0;
    Place(ModeButton);
    Place(PlatformButton);
    Place(BuildButton);
    Place(ProgramRunButton);
    Place(DebugButton);
    Place(ProgramStopButton);
    if Wanted <> Width then
      SetBounds(Left + Width - Wanted, Top, Wanted, Height);
  finally
    EnableAlign;
  end;
end;

procedure TTyRunBarFrame.Ask(ACommand: TTyRunCommand);
begin
  if Assigned(FOnCommand) then
    FOnCommand(Self, ACommand);
end;

procedure TTyRunBarFrame.BuildButtonClick(Sender: TObject);
begin
  Ask(trcBuild);
end;

procedure TTyRunBarFrame.RunButtonClick(Sender: TObject);
begin
  Ask(trcRun);
end;

procedure TTyRunBarFrame.DebugButtonClick(Sender: TObject);
begin
  Ask(trcDebug);
end;

procedure TTyRunBarFrame.StopButtonClick(Sender: TObject);
begin
  Ask(trcStop);
end;

procedure TTyRunBarFrame.AddChoice(AMenu: TTyPopupMenu;
  const ACaption: string; ACurrent: Boolean; AOnClick: TNotifyEvent);
var
  Item: TMenuItem;
begin
  Item := TMenuItem.Create(AMenu);
  Item.Caption := ACaption;
  Item.RadioItem := True;
  Item.Checked := ACurrent;
  Item.Tag := AMenu.Items.Count;
  Item.OnClick := AOnClick;
  AMenu.Items.Add(Item);
end;

procedure TTyRunBarFrame.ModeButtonDropDown(Sender: TObject);
var
  Mode: string;
begin
  ModeMenu.Items.Clear;
  for Mode in FFacts.Modes do
    AddChoice(ModeMenu, Mode, SameText(Mode, FFacts.ActiveMode),
      @HandleModeClick);
end;

procedure TTyRunBarFrame.PlatformButtonDropDown(Sender: TObject);
var
  Index: Integer;
  Item: TMenuItem;
begin
  PlatformMenu.Items.Clear;
  for Index := 0 to High(FFacts.Platforms) do
    AddChoice(PlatformMenu, FFacts.Platforms[Index].Caption,
      FFacts.Platforms[Index].Name = FFacts.ActivePlatform.Name,
      @HandlePlatformClick);
  Item := TMenuItem.Create(PlatformMenu);
  Item.Caption := '-';
  PlatformMenu.Items.Add(Item);
  Item := TMenuItem.Create(PlatformMenu);
  Item.Caption := AddCompilerCaption;
  Item.OnClick := @HandleAddCompiler;
  PlatformMenu.Items.Add(Item);
end;

procedure TTyRunBarFrame.HandleModeClick(Sender: TObject);
var
  Place: PtrInt;
begin
  Place := (Sender as TMenuItem).Tag;
  if Assigned(FOnChooseMode) and (Place <= High(FFacts.Modes)) then
    FOnChooseMode(Self, FFacts.Modes[Place]);
end;

procedure TTyRunBarFrame.HandlePlatformClick(Sender: TObject);
var
  Place: PtrInt;
begin
  Place := (Sender as TMenuItem).Tag;
  if Assigned(FOnChoosePlatform) and (Place <= High(FFacts.Platforms)) then
    FOnChoosePlatform(Self, FFacts.Platforms[Place].Name);
end;

procedure TTyRunBarFrame.HandleAddCompiler(Sender: TObject);
begin
  Ask(trcAddCompiler);
end;

end.
