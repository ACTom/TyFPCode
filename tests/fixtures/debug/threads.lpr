program threads;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, SyncObjs, people;

type
  TWaiter = class(TThread)
  private
    FEnd: TEvent;
    FReady: TEvent;
    FReason: string;
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
  end;

  TCounter = class(TThread)
  private
    FCount: Integer;
    procedure CountOne(AStep: Integer);
  protected
    procedure Execute; override;
  end;

  TBrief = class(TThread)
  protected
    procedure Execute; override;
  end;

constructor TWaiter.Create;
begin
  FEnd := TEvent.Create(nil, True, False, '');
  FReady := TEvent.Create(nil, True, False, '');
  inherited Create(False);
end;

destructor TWaiter.Destroy;
begin
  inherited Destroy;
  FReady.Free;
  FEnd.Free;
end;

procedure TWaiter.Execute;
var
  Person: TPerson;
  Turns: Integer;
begin
  NameThreadForDebugging('Waiter');
  FReason := 'waits for the end';
  Turns := 41;
  Person := TPerson.Create('Wanda');
  FReady.SetEvent;
  FEnd.WaitFor(INFINITE);
  Inc(Turns);
  Person.Free;
end;

procedure TCounter.CountOne(AStep: Integer);
var
  Before: Integer;
begin
  Before := FCount;
  FCount := Before + AStep;
  Sleep(1);
end;

procedure TCounter.Execute;
begin
  while not Terminated do
    CountOne(2);
end;

procedure TBrief.Execute;
begin
  Sleep(1);
end;

procedure Look;
var
  Brief: TBrief;
  Local: Integer;
begin
  Local := 5;
  Brief := TBrief.Create(True);
  WriteLn('before the brief one');
  Brief.Start;
  Brief.WaitFor;
  Brief.Free;
  WriteLn('after the brief one ', Local);
end;

procedure Moves;
var
  Index: Integer;
  Text: string;
begin
  Text := 'text ' + IntToStr(ParamCount);
  WriteLn('one');
  WriteLn('two');
  WriteLn('three');
  try
    WriteLn('in try');
  finally
    WriteLn('in finally');
  end;
  for Index := 1 to 2 do
    WriteLn('loop ', Index);

  try
    raise Exception.Create('raised ' + Text);
  except
    on E: Exception do
      WriteLn('caught ', E.Message);
  end;
  WriteLn('four');
end;

var
  Counter: TCounter;
  Waiter: TWaiter;
begin
  SetTextCodePage(Output, CP_UTF8);
  Waiter := TWaiter.Create;
  Waiter.FReady.WaitFor(INFINITE);
  Sleep(20);
  Counter := TCounter.Create(False);
  while Counter.FCount < 4 do
    Sleep(1);
  if ParamCount > 0 then
    Sleep(60000);
  Look;
  Texts;
  Moves;
  Counter.Terminate;
  Counter.WaitFor;
  Counter.Free;
  Waiter.FEnd.SetEvent;
  Waiter.WaitFor;
  Waiter.Free;
  WriteLn('end');
end.
