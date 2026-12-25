unit test_mainform_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls,
  tyfpcode.core.process, tyfpcode.mainform, tyfpcode.term.session;

const
  ExpectedMemoCount = 5;

type
  TQueuedTerminalProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FOutputQueue: UTF8String;
    FRunning: Boolean;
    FStarted: Boolean;
    FStartedDirectory: string;
    FStartedProgram: string;
    FEnded: Boolean;
    FExitCode: Integer;
  public
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
    procedure QueueOutput(const AText: UTF8String);
    property StartedDirectory: string read FStartedDirectory;
    property StartedProgram: string read FStartedProgram;
    procedure EndWith(AExitCode: Integer);
  end;

  TQueuedTerminalMainForm = class(TMainForm)
  protected
    function CreateTerminalProvider: ITyTerminalProvider; override;
  public
    function OpenExternalUrl(const AUrl: string): Boolean; override;
    procedure ResetBrowserOpenForTest;
    function BrowserOpenedUrlForTest: string;
    function BrowserOpenCountForTest: Integer;
  end;

var
  QueuedTerminalProviders: array of TQueuedTerminalProvider;

function LivesInside(AControl, AAncestor: TComponent): Boolean;
function CheckIconSizes(AForm: TMainForm): Integer;

implementation

uses
  fpcunit, tyControls.GlyphButtons;

var
  QueuedBrowserOpenedUrl: string;
  QueuedBrowserOpenCount: Integer;

function CheckIconSizes(AForm: TMainForm): Integer;
const
  TitleBarSize = 16;
  ToolSize = 14;

  procedure Check(AOwner: TComponent);
  var
    Index, Wanted: Integer;
    Part: TComponent;
  begin
    for Index := 0 to AOwner.ComponentCount - 1 do
    begin
      Part := AOwner.Components[Index];
      if (Part is TTySpeedButton) and
        (TTySpeedButton(Part).GlyphName <> '') then
      begin
        Wanted := ToolSize;
        if LivesInside(Part, AForm.AppTitleBar) then
          Wanted := TitleBarSize;
        TAssert.AssertEquals('the icon of ' + Part.Name, Wanted,
          TTySpeedButton(Part).GlyphSize);
        Inc(Result);
      end;
      Check(Part);
    end;
  end;

begin
  Result := 0;
  Check(AForm);
end;

function LivesInside(AControl, AAncestor: TComponent): Boolean;
var
  Walker: TControl;
begin
  Result := False;
  if not ((AControl is TControl) and Assigned(AAncestor)) then
    Exit;
  Walker := TControl(AControl).Parent;
  while Assigned(Walker) do
  begin
    if Walker = AAncestor then
      Exit(True);
    Walker := Walker.Parent;
  end;
end;

function TQueuedTerminalProvider.ProviderKind: string;
begin
  Result := 'queued-test-conpty';
end;

function TQueuedTerminalProvider.IsTerminalEmulator: Boolean;
begin
  Result := True;
end;

function TQueuedTerminalProvider.SessionLabel: string;
begin
  Result := 'queued test session';
end;

function TQueuedTerminalProvider.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TQueuedTerminalProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := FExitCode;
  Result := FEnded;
end;

procedure TQueuedTerminalProvider.EndWith(AExitCode: Integer);
begin
  FExitCode := AExitCode;
  FEnded := True;
  FRunning := False;
end;

function TQueuedTerminalProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
begin
  FStarted := True;
  FRunning := True;
  FStartedDirectory := AWorkingDirectory;
  FStartedProgram := AExecutable;
  if Length(AArguments) > 0 then
    FStartedProgram := AExecutable + ' ' + string.Join(' ', AArguments);
  AError := '';
  Result := True;
end;

procedure TQueuedTerminalProvider.Resize(ACols, ARows: Integer);
begin
end;

procedure TQueuedTerminalProvider.WriteInput(const AData: UTF8String);
begin
end;

function TQueuedTerminalProvider.DrainOutput: UTF8String;
begin
  Result := FOutputQueue;
  FOutputQueue := '';
end;

procedure TQueuedTerminalProvider.Stop;
begin
  FRunning := False;
end;

procedure TQueuedTerminalProvider.QueueOutput(const AText: UTF8String);
begin
  FOutputQueue := FOutputQueue + AText;
end;

function TQueuedTerminalMainForm.CreateTerminalProvider: ITyTerminalProvider;
var
  Fresh: TQueuedTerminalProvider;
begin
  Fresh := TQueuedTerminalProvider.Create;
  SetLength(QueuedTerminalProviders, Length(QueuedTerminalProviders) + 1);
  QueuedTerminalProviders[High(QueuedTerminalProviders)] := Fresh;
  Result := Fresh;
end;

function TQueuedTerminalMainForm.OpenExternalUrl(
  const AUrl: string): Boolean;
begin
  Inc(QueuedBrowserOpenCount);
  QueuedBrowserOpenedUrl := AUrl;
  Result := True;
end;

procedure TQueuedTerminalMainForm.ResetBrowserOpenForTest;
begin
  QueuedBrowserOpenedUrl := '';
  QueuedBrowserOpenCount := 0;
end;

function TQueuedTerminalMainForm.BrowserOpenedUrlForTest: string;
begin
  Result := QueuedBrowserOpenedUrl;
end;

function TQueuedTerminalMainForm.BrowserOpenCountForTest: Integer;
begin
  Result := QueuedBrowserOpenCount;
end;

end.
