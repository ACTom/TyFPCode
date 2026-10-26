unit tyfpcode.ext.protocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  ExtProtocolName = 'tyfpcode-ext';
  ExtProtocolMajor = 1;
  ExtProtocolMinor = 0;

type
  TTyExtensionProtocol = class
    class function Negotiate(const AExtensionId, AHostSession: string;
      AExtensionMajor, AHostMajor, AExtensionMinor,
      AHostMinor: Integer; out ALease, AReason: string): Boolean;
    class function TryAcceptAnswer(const AExpectedSession,
      AAnswerSession: string; AExpectedEpoch, AAnswerEpoch: Int64;
      out AReason: string): Boolean;
    class function TryDecodeField(const ALine, AField: string;
      out AValue: string): Boolean;
  end;

implementation

class function TTyExtensionProtocol.Negotiate(const AExtensionId,
  AHostSession: string; AExtensionMajor, AHostMajor, AExtensionMinor,
  AHostMinor: Integer; out ALease, AReason: string): Boolean;
begin
  ALease := '';
  AReason := '';
  if AExtensionMajor <> AHostMajor then
  begin
    AReason := 'protocol major ' + IntToStr(AExtensionMajor) +
      ' does not match host major ' + IntToStr(AHostMajor) +
      ' and was refused.';
    Exit(False);
  end;
  ALease := 'lease:' + AExtensionId + ':' + AHostSession + ':' +
    IntToStr(AHostMajor) + '.' + IntToStr(AHostMinor);
  Result := True;
end;

class function TTyExtensionProtocol.TryAcceptAnswer(const AExpectedSession,
  AAnswerSession: string; AExpectedEpoch, AAnswerEpoch: Int64;
  out AReason: string): Boolean;
begin
  if AAnswerSession <> AExpectedSession then
  begin
    AReason := 'stale session "' + AAnswerSession +
      '" does not match "' + AExpectedSession + '" and was discarded.';
    Exit(False);
  end;
  if AAnswerEpoch <> AExpectedEpoch then
  begin
    AReason := 'obsolete epoch ' + IntToStr(AAnswerEpoch) +
      ' does not match ' + IntToStr(AExpectedEpoch) + ' and was discarded.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

class function TTyExtensionProtocol.TryDecodeField(const ALine,
  AField: string; out AValue: string): Boolean;
var
  Prefix: string;
begin
  Prefix := AField + '=';
  if Copy(ALine, 1, Length(Prefix)) <> Prefix then
    Exit(False);
  AValue := Copy(ALine, Length(Prefix) + 1, Length(ALine));
  Result := True;
end;

end.
