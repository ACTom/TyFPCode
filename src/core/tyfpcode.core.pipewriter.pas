unit tyfpcode.core.pipewriter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SyncObjs;

type
  TTyPipeWriter = class(TThread)
  private
    FEnding: Boolean;
    FLock: TCriticalSection;
    FOnEnded: TThreadMethod;
    FQueue: array of UTF8String;
    FStream: TStream;
    FWake: TEvent;
    function TakeNext(out AData: UTF8String; out AEnding: Boolean): Boolean;
    function WriteWhole(const AData: UTF8String): Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create(AStream: TStream; AOnEnded: TThreadMethod);
    destructor Destroy; override;
    procedure Abandon;
    procedure EndAfterQueue;
    procedure Enqueue(const AData: UTF8String);
  end;

implementation

uses
  {$IFDEF WINDOWS}Windows,{$ENDIF}
  SysUtils;

const
  AbandonRetryMs = 5;
  WriteChunkBytes = 65536;

{$IFDEF WINDOWS}
function CancelSynchronousIo(AThread: THandle): LongBool; stdcall;
  external 'kernel32.dll' name 'CancelSynchronousIo';
{$ENDIF}

constructor TTyPipeWriter.Create(AStream: TStream; AOnEnded: TThreadMethod);
begin
  FStream := AStream;
  FOnEnded := AOnEnded;
  FLock := SyncObjs.TCriticalSection.Create;
  FWake := SyncObjs.TEvent.Create(nil, False, False, '');
  inherited Create(False);
end;

destructor TTyPipeWriter.Destroy;
begin
  Abandon;
  inherited Destroy;
  FWake.Free;
  FLock.Free;
end;

procedure TTyPipeWriter.Abandon;
begin
  Terminate;
  FWake.SetEvent;
  while not Finished do
  begin
    {$IFDEF WINDOWS}
    CancelSynchronousIo(Handle);
    {$ENDIF}
    SysUtils.Sleep(AbandonRetryMs);
  end;
end;

procedure TTyPipeWriter.Enqueue(const AData: UTF8String);
begin
  if AData = '' then
    Exit;
  FLock.Acquire;
  try
    SetLength(FQueue, Length(FQueue) + 1);
    FQueue[High(FQueue)] := AData;
  finally
    FLock.Release;
  end;
  FWake.SetEvent;
end;

procedure TTyPipeWriter.EndAfterQueue;
begin
  FLock.Acquire;
  try
    FEnding := True;
  finally
    FLock.Release;
  end;
  FWake.SetEvent;
end;

function TTyPipeWriter.TakeNext(out AData: UTF8String;
  out AEnding: Boolean): Boolean;
var
  Index: Integer;
begin
  AData := '';
  FLock.Acquire;
  try
    Result := Length(FQueue) > 0;
    AEnding := FEnding and not Result;
    if not Result then
      Exit;
    AData := FQueue[0];
    for Index := 1 to High(FQueue) do
      FQueue[Index - 1] := FQueue[Index];
    SetLength(FQueue, Length(FQueue) - 1);
  finally
    FLock.Release;
  end;
end;

function TTyPipeWriter.WriteWhole(const AData: UTF8String): Boolean;
var
  Chunk, Offset, Written: Integer;
begin
  Offset := 1;
  while Offset <= Length(AData) do
  begin
    if Terminated then
      Exit(False);
    Chunk := Length(AData) - Offset + 1;
    if Chunk > WriteChunkBytes then
      Chunk := WriteChunkBytes;
    Written := FStream.Write(AData[Offset], Chunk);
    if Written <= 0 then
      Exit(False);
    Inc(Offset, Written);
  end;
  Result := True;
end;

procedure TTyPipeWriter.Execute;
var
  Data: UTF8String;
  Ending: Boolean;
begin
  while not Terminated do
  begin
    if TakeNext(Data, Ending) then
    begin
      if not WriteWhole(Data) then
        Exit;
    end
    else if Ending then
    begin
      FOnEnded();
      Exit;
    end
    else
      FWake.WaitFor(INFINITE);
  end;
end;

end.
