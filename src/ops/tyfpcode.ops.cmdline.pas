unit tyfpcode.ops.cmdline;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsLaunchIntent = class
  private
    FOperands: TStringList;
    FGotoText: string;
    FLineText: string;
    FColumnText: string;
    FWait: Boolean;
    FWorkspace: string;
    FNewWindow: Boolean;
    FReuseWindow: Boolean;
    FNewProcess: Boolean;
    FUserProfile: string;
    FTemporaryProfile: Boolean;
    FSafeMode: Boolean;
    FDisableExtensions: Boolean;
    FDesignerSafeMode: Boolean;
    FResetLayout: Boolean;
    FUserDataDir: string;
    FExtensionsDir: string;
    FLocale: string;
    FLogLevel: string;
    FLogFile: string;
    FWantVersion: Boolean;
    FWantHelp: Boolean;
    function Refuse(const AReason: string; out AOutReason: string): Boolean;
    function GetOperandText: string;
  public
    constructor Create;
    destructor Destroy; override;
    function TryParse(const AArgs: array of string; out AReason: string): Boolean;
    function HelpText: string;
    property OperandText: string read GetOperandText;
    property GotoText: string read FGotoText;
  end;

implementation

constructor TTyOpsLaunchIntent.Create;
begin
  inherited Create;
  FOperands := TStringList.Create;
end;

destructor TTyOpsLaunchIntent.Destroy;
begin
  FOperands.Free;
  inherited Destroy;
end;

function TTyOpsLaunchIntent.Refuse(const AReason: string;
  out AOutReason: string): Boolean;
begin
  AOutReason := AReason;
  Result := False;
end;

function TTyOpsLaunchIntent.GetOperandText: string;
begin
  Result := FOperands.Text;
end;

function TTyOpsLaunchIntent.HelpText: string;
begin
  Result :=
    'tyfpcode [workspace | project | package | directory | file...]' + LineEnding +
    '--goto <file:line[:column]>' + LineEnding +
    '--line <number>' + LineEnding +
    '--column <number>' + LineEnding +
    '--wait' + LineEnding +
    '--workspace <path>' + LineEnding +
    '--new-window' + LineEnding +
    '--reuse-window' + LineEnding +
    '--new-process' + LineEnding +
    '--user-profile <name-or-id>' + LineEnding +
    '--temporary-profile' + LineEnding +
    '--safe-mode' + LineEnding +
    '--disable-extensions' + LineEnding +
    '--designer-safe-mode' + LineEnding +
    '--reset-layout' + LineEnding +
    '--user-data-dir <path>' + LineEnding +
    '--extensions-dir <path>' + LineEnding +
    '--locale <locale>' + LineEnding +
    '--log-level <level>' + LineEnding +
    '--log-file <path>' + LineEnding +
    '--version' + LineEnding +
    '--help';
end;

function TTyOpsLaunchIntent.TryParse(const AArgs: array of string;
  out AReason: string): Boolean;
var
  Index: Integer;
  Sealed: Boolean;
  Token: string;

  function NeedValue(out AValue: string): Boolean;
  begin
    if Index + 1 > High(AArgs) then
    begin
      AReason := 'switch "' + Token + '" needs a value and was refused.';
      Exit(False);
    end;
    Inc(Index);
    AValue := AArgs[Index];
    Result := True;
  end;

begin
  FOperands.Clear;
  FGotoText := '';
  Sealed := False;
  Index := Low(AArgs);
  while Index <= High(AArgs) do
  begin
    Token := AArgs[Index];
    if Sealed or (Token = '') or (Token[1] <> '-') then
    begin
      FOperands.Add(Token);
      Inc(Index);
      Continue;
    end;
    if Token = '--' then
    begin
      Sealed := True;
      Inc(Index);
      Continue;
    end;
    if Token = '--goto' then
    begin
      if not NeedValue(FGotoText) then
        Exit(False);
    end
    else if Token = '--line' then
    begin
      if not NeedValue(FLineText) then
        Exit(False);
    end
    else if Token = '--column' then
    begin
      if not NeedValue(FColumnText) then
        Exit(False);
    end
    else if Token = '--wait' then
      FWait := True
    else if Token = '--workspace' then
    begin
      if not NeedValue(FWorkspace) then
        Exit(False);
    end
    else if Token = '--new-window' then
      FNewWindow := True
    else if Token = '--reuse-window' then
      FReuseWindow := True
    else if Token = '--new-process' then
      FNewProcess := True
    else if Token = '--user-profile' then
    begin
      if not NeedValue(FUserProfile) then
        Exit(False);
    end
    else if Token = '--temporary-profile' then
      FTemporaryProfile := True
    else if Token = '--safe-mode' then
      FSafeMode := True
    else if Token = '--disable-extensions' then
      FDisableExtensions := True
    else if Token = '--designer-safe-mode' then
      FDesignerSafeMode := True
    else if Token = '--reset-layout' then
      FResetLayout := True
    else if Token = '--user-data-dir' then
    begin
      if not NeedValue(FUserDataDir) then
        Exit(False);
    end
    else if Token = '--extensions-dir' then
    begin
      if not NeedValue(FExtensionsDir) then
        Exit(False);
    end
    else if Token = '--locale' then
    begin
      if not NeedValue(FLocale) then
        Exit(False);
    end
    else if Token = '--log-level' then
    begin
      if not NeedValue(FLogLevel) then
        Exit(False);
    end
    else if Token = '--log-file' then
    begin
      if not NeedValue(FLogFile) then
        Exit(False);
    end
    else if Token = '--version' then
      FWantVersion := True
    else if Token = '--help' then
      FWantHelp := True
    else
      Exit(Refuse('unknown switch "' + Token + '" was refused.', AReason));
    Inc(Index);
  end;
  if FNewWindow and FReuseWindow then
    Exit(Refuse('conflicting switches "--new-window" and "--reuse-window" were refused.', AReason));
  if FTemporaryProfile and (FUserProfile <> '') then
    Exit(Refuse('conflicting switches "--temporary-profile" and "--user-profile" were refused.', AReason));
  AReason := '';
  Result := True;
end;

end.
