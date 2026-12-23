unit tyfpcode.designerhost.loop;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, InterfaceBase, tyfpcode.design.protocol,
  tyfpcode.designerhost.engine;

type
  TTyDesignerHostLoop = class
  private
    FEngine: TTyDesignerHostEngine;
    FFinished: Boolean;
    FAnswers: THandle;
    FEnded: Boolean;
    FGuard: TRTLCriticalSection;
    FHandler: PEventHandler;
    FLines: TStringList;
    FSignal: THandle;
    FTaken: TStringList;
    procedure AnswerLine(const ALine: string);
    procedure AnswerWhileBusy;
    procedure HandleException(Sender: TObject; E: Exception);
    procedure HandleFormShown(Sender: TObject; Form: TCustomForm);
    procedure HandleSignal(AData: PtrInt; AFlags: DWord);
    procedure RaiseDialog(const ARequest: TTyDesignerRequest);
    procedure HandleNotice(Sender: TObject;
      const AResponse: TTyDesignerResponse);
  public
    constructor Create(AEngine: TTyDesignerHostEngine);
    destructor Destroy; override;
    procedure Respond(const AResponse: TTyDesignerResponse);
    procedure Run;
    procedure Take(const ALine: string);
    procedure TakeEnd;
  end;

implementation

uses
  Windows, LCLIntf;

type
  TTyLineReader = class(TThread)
  private
    FLoop: TTyDesignerHostLoop;
  protected
    procedure Execute; override;
  public
    constructor Create(ALoop: TTyDesignerHostLoop);
  end;

constructor TTyLineReader.Create(ALoop: TTyDesignerHostLoop);
begin
  FLoop := ALoop;
  FreeOnTerminate := True;
  inherited Create(False);
end;

procedure TTyLineReader.Execute;
var
  Buffer: array[0..65535] of Char;
  Cut: SizeInt;
  Got: DWord;
  Rest, Part: string;
begin
  Rest := '';
  Got := 0;
  while ReadFile(GetStdHandle(STD_INPUT_HANDLE), Buffer, SizeOf(Buffer), Got,
    nil) and (Got > 0) do
  begin
    SetString(Part, PChar(@Buffer[0]), Got);
    Rest := Rest + Part;
    Cut := Pos(DesignerProtocolLineTerminator, Rest);
    while Cut > 0 do
    begin
      FLoop.Take(Copy(Rest, 1, Cut - 1));
      Delete(Rest, 1, Cut);
      Cut := Pos(DesignerProtocolLineTerminator, Rest);
    end;
  end;
  FLoop.TakeEnd;
end;

constructor TTyDesignerHostLoop.Create(AEngine: TTyDesignerHostEngine);
begin
  inherited Create;
  FEngine := AEngine;
  FLines := TStringList.Create;
  FTaken := TStringList.Create;
  InitCriticalSection(FGuard);
  FSignal := CreateEvent(nil, False, False, nil);
  FHandler := AddEventHandler(FSignal, 0, @HandleSignal, 0);
  FAnswers := GetStdHandle(STD_OUTPUT_HANDLE);
  TextRec(Output).Handle := TextRec(ErrOutput).Handle;
  TextRec(StdOut).Handle := TextRec(StdErr).Handle;
  SetStdHandle(STD_OUTPUT_HANDLE, GetStdHandle(STD_ERROR_HANDLE));
  FEngine.OnNotice := @HandleNotice;
  Application.OnException := @HandleException;
  Screen.AddHandlerFormVisibleChanged(@HandleFormShown);
end;

destructor TTyDesignerHostLoop.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  Screen.RemoveAllHandlersOfObject(Self);
  Application.OnException := nil;
  FEngine.OnNotice := nil;
  RemoveEventHandler(FHandler);
  CloseHandle(FSignal);
  DoneCriticalSection(FGuard);
  FTaken.Free;
  FLines.Free;
  inherited Destroy;
end;

procedure TTyDesignerHostLoop.Take(const ALine: string);
var
  Reason: string;
  Request: TTyDesignerRequest;
begin
  if (Pos('"' + DesignerVerbName(dsvRaise) + '"', ALine) > 0) and
    DecodeDesignerRequest(ALine, Request, Reason) and
    (Request.Verb = dsvRaise) then
  begin
    RaiseDialog(Request);
    Exit;
  end;
  EnterCriticalSection(FGuard);
  try
    FTaken.Add(ALine);
  finally
    LeaveCriticalSection(FGuard);
  end;
  SetEvent(FSignal);
end;

procedure TTyDesignerHostLoop.TakeEnd;
begin
  FEnded := True;
  SetEvent(FSignal);
end;

procedure TTyDesignerHostLoop.RaiseDialog(
  const ARequest: TTyDesignerRequest);
var
  Response: TTyDesignerResponse;
begin
  FEngine.RaiseWindow;
  Response := Default(TTyDesignerResponse);
  Response.Verb := ARequest.Verb;
  Response.Correlation := ARequest.Correlation;
  Response.SessionId := FEngine.SessionId;
  Response.SessionGeneration := FEngine.SessionGeneration;
  Response.LfmDocumentVersion := ARequest.LfmDocumentVersion;
  Response.DesignRevision := ARequest.DesignRevision;
  Response.Outcome := dvoOk;
  Respond(Response);
end;

procedure TTyDesignerHostLoop.HandleException(Sender: TObject; E: Exception);
begin
  WriteLn(StdErr, E.ClassName, ': ', E.Message);
  if FEngine.WindowOpen then
    Application.ShowException(E);
end;

procedure TTyDesignerHostLoop.HandleFormShown(Sender: TObject;
  Form: TCustomForm);
var
  Desk: TRect;
begin
  if not Form.Visible or not FEngine.IsDialog(Form) then
    Exit;
  Desk := FEngine.Desk;
  if Desk.Right > Desk.Left then
    Form.SetBounds(Desk.Left + (Desk.Right - Desk.Left - Form.Width) div 2,
      Desk.Top + (Desk.Bottom - Desk.Top - Form.Height) div 2, Form.Width,
      Form.Height);
  SetForegroundWindow(Form.Handle);
end;

procedure TTyDesignerHostLoop.HandleSignal(AData: PtrInt; AFlags: DWord);
var
  Line: string;
begin
  EnterCriticalSection(FGuard);
  try
    FLines.AddStrings(FTaken);
    FTaken.Clear;
  finally
    LeaveCriticalSection(FGuard);
  end;
  if FEnded then
  begin
    FFinished := True;
    Application.Terminate;
    Exit;
  end;
  if FEngine.Handling then
  begin
    AnswerWhileBusy;
    Exit;
  end;
  while FLines.Count > 0 do
  begin
    Line := FLines[0];
    FLines.Delete(0);
    AnswerLine(Line);
  end;
end;

procedure TTyDesignerHostLoop.AnswerWhileBusy;
var
  Line: string;
begin
  while (FLines.Count > 0) and FEngine.DialogOpen do
  begin
    Line := FLines[0];
    FLines.Delete(0);
    AnswerLine(Line);
  end;
end;

procedure TTyDesignerHostLoop.AnswerLine(const ALine: string);
var
  Reason: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
begin
  if Trim(ALine) = '' then
    Exit;
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoProtocolError;
  if not DecodeDesignerRequest(ALine, Request, Reason) then
  begin
    Response.Reason := Reason;
    Respond(Response);
    Exit;
  end;
  try
    Response := FEngine.Handle(Request);
    FEngine.DropPaints;
  except
    on E: Exception do
    begin
      Response := Default(TTyDesignerResponse);
      Response.Verb := Request.Verb;
      Response.Correlation := Request.Correlation;
      Response.SessionId := FEngine.SessionId;
      Response.SessionGeneration := FEngine.SessionGeneration;
      Response.LfmDocumentVersion := Request.LfmDocumentVersion;
      Response.DesignRevision := FEngine.DesignRevision;
      Response.Outcome := dvoRefused;
      Response.Reason := E.ClassName + ': ' + E.Message;
    end;
  end;
  Respond(Response);
end;

procedure TTyDesignerHostLoop.HandleNotice(Sender: TObject;
  const AResponse: TTyDesignerResponse);
begin
  Respond(AResponse);
end;

procedure TTyDesignerHostLoop.Respond(const AResponse: TTyDesignerResponse);
var
  Line: string;
  Place: SizeInt;
  Written: DWord;
begin
  Line := AResponse.Encode + DesignerProtocolLineTerminator;
  Place := 1;
  EnterCriticalSection(FGuard);
  try
    while Place <= Length(Line) do
    begin
      if not WriteFile(FAnswers, Line[Place],
        Length(Line) - Place + 1, Written, nil) or (Written = 0) then
        Exit;
      Inc(Place, Written);
    end;
  finally
    LeaveCriticalSection(FGuard);
  end;
end;

procedure TTyDesignerHostLoop.Run;
begin
  TTyLineReader.Create(Self);
  while not FFinished do
    Application.HandleMessage;
end;

end.
