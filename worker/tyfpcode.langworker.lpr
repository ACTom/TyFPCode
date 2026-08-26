program tyfpcode.langworker;

{$mode objfpc}{$H+}

uses
  SysUtils, CodeToolManager, tyfpcode.lang.protocol;

begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(ProtocolName, ' ', ProtocolVersion);
    WriteLn('codetools linked: ', Assigned(CodeToolBoss));
    Halt(0);
  end;
  WriteLn('this program is driven over stdin; see --selftest');
  Halt(2);
end.
