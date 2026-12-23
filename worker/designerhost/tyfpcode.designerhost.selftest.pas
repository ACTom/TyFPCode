unit tyfpcode.designerhost.selftest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.designerhost.engine;

procedure RewriteForms(AEngine: TTyDesignerHostEngine);
function RunSelfTest(AEngine: TTyDesignerHostEngine): Boolean;

implementation

uses
  tyfpcode.design.protocol, tyfpcode.design.details,
  tyfpcode.designerhost.profile;

const
  SelfTestForm = 'object SelfTestForm: TTyForm'#13#10 +
    '  Left = 100'#13#10'  Height = 320'#13#10'  Top = 100'#13#10 +
    '  Width = 480'#13#10'  Caption = ''Self test'''#13#10 +
    '  object OkButton: TTyButton'#13#10'    Left = 24'#13#10 +
    '    Height = 40'#13#10'    Top = 24'#13#10'    Width = 160'#13#10 +
    '    Caption = ''OK'''#13#10'    OnClick = OkButtonClick'#13#10 +
    '  end'#13#10'end'#13#10;

procedure RewriteForms(AEngine: TTyDesignerHostEngine);
var
  Index: Integer;
  Root: TComponent;
  Text: TStringList;
begin
  Text := TStringList.Create;
  try
    for Index := 1 to ParamCount do
    begin
      if Copy(ParamStr(Index), 1, 2) = '--' then
        Continue;
      WriteLn('=== ', ParamStr(Index));
      try
        Text.LoadFromFile(ParamStr(Index));
        Root := AEngine.Forms_.Read(Text.Text, ParamStr(Index), '');
        try
          if AEngine.Forms_.Unresolved.Count > 0 then
            WriteLn('??? ', AEngine.Forms_.Unresolved.CommaText);
          Write(AEngine.Forms_.Write(Root));
        finally
          Root.Free;
        end;
      except
        on E: Exception do
          WriteLn('!!! ', E.ClassName, ': ', E.Message);
      end;
    end;
  finally
    Text.Free;
  end;
end;

function RunSelfTest(AEngine: TTyDesignerHostEngine): Boolean;
var
  Change: TTyDesignChange;
  Reason: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  RoundTrip: string;
begin
  WriteLn(DesignerProtocolName, ' ', DesignerProtocolVersion);
  WriteLn('DESIGNERHOST-CLASSES count=', DesignRegistry.Count, ' problems=',
    DesignRegistry.Problems.Count);
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvOpen;
  Request.SessionId := AEngine.SessionId;
  Request.SessionGeneration := AEngine.SessionGeneration;
  Request.LfmDocumentVersion := 1;
  Request.Payload := SelfTestForm;
  Request.UnitText := 'unit selftest; interface type ' +
    'SelfTestForm = class(TTyForm) end; implementation end.';
  Response := AEngine.Handle(Request);
  WriteLn('DESIGNERHOST-ROOT class=', AEngine.Root.ClassName, ' name=',
    AEngine.Root.Name);
  WriteLn('DESIGNERHOST-CHILD class=', AEngine.Root.Components[0].ClassName,
    ' name=', AEngine.Root.Components[0].Name);
  Request.Verb := dsvChange;
  Request.DesignRevision := AEngine.DesignRevision;
  Request.Operation := 'set';
  Request.Components := 'OkButton';
  Request.Name := 'Left';
  Request.Value := '32';
  Response := AEngine.Handle(Request);
  RoundTrip := 'MISMATCH';
  if (Response.Outcome = dvoOk) and
    DecodeDesignChange(Response.Payload, Change, Reason) and
    (Change.Lfm = StringReplace(SelfTestForm, 'Left = 24', 'Left = 32', []))
  then
    RoundTrip := 'MATCH';
  WriteLn('DESIGNERHOST-ROUNDTRIP ', RoundTrip);
  Result := RoundTrip = 'MATCH';
end;

end.
