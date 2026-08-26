unit test_lang_protocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.protocol;

type
  TLangProtocolTests = class(TTestCase)
  published
    procedure LangDirectoryLinksIntoTheSuite;
  end;

implementation

procedure TLangProtocolTests.LangDirectoryLinksIntoTheSuite;
begin
  AssertEquals('The protocol names itself', 'tyfpcode-lang', ProtocolName);
  AssertEquals('The protocol carries a version', 1, ProtocolVersion);
end;

initialization
  RegisterTest(TLangProtocolTests);

end.
