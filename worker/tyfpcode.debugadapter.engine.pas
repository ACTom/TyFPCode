unit tyfpcode.debugadapter.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.debug.protocol;

type
  TTyDebugAdapterEngine = class
  private
    FLaunched: Boolean;
    FSessionId: string;
  public
    constructor Create(const ASessionId: string);
    function Handle(const ARequest: TTyDebugRequest): TTyDebugResponse;
    property Launched: Boolean read FLaunched;
    property SessionId: string read FSessionId;
  end;

implementation

constructor TTyDebugAdapterEngine.Create(const ASessionId: string);
begin
  inherited Create;
  FSessionId := ASessionId;
end;

function TTyDebugAdapterEngine.Handle(
  const ARequest: TTyDebugRequest): TTyDebugResponse;
begin
  Result := Default(TTyDebugResponse);
  Result.Correlation := ARequest.Correlation;
  Result.SessionId := FSessionId;
  Result.StopEpoch := ARequest.StopEpoch;
  Result.ProcessId := ARequest.ProcessId;
  Result.ThreadId := ARequest.ThreadId;
  Result.FrameId := ARequest.FrameId;
  case ARequest.Verb of
    dbgLaunch:
      begin
        FLaunched := True;
        Result.Outcome := dbgOk;
        Result.Reason := 'the stub backend launched.';
      end;
    dbgBreak:
      begin
        Result.Outcome := dbgOk;
        Result.Reason := 'the stub backend stopped on the breakpoint.';
      end;
    dbgVariables:
      begin
        Result.Outcome := dbgOk;
        Result.Payload := 'Counter=1';
      end;
    dbgTerminate:
      begin
        FLaunched := False;
        Result.Outcome := dbgOk;
        Result.Reason := 'the stub backend exited.';
      end;
    else
      begin
        Result.Outcome := dbgProtocolError;
        Result.Reason := 'the debug verb "' +
          DebugVerbName(ARequest.Verb) +
          '" is not supported by the stub backend.';
      end;
  end;
end;

end.
