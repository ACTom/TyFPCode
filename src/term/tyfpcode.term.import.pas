unit tyfpcode.term.import;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.term.tools;

type
  TTyImportStrings = array of string;

  TTyImportedTool = record
    Tool: TTyExternalTool;
    Environment: TTyImportStrings;
    Scanners: TTyImportStrings;
  end;

  TTyImportedToolArray = array of TTyImportedTool;

  TTyImportReport = record
    Tools: TTyImportedToolArray;
    ReviewItems: array of string;
  end;

function TryImportExtTools(const ADocument: string;
  out AReport: TTyImportReport; out AError: string): Boolean;

implementation

uses
  laz2_DOM, laz2_XMLRead;

const
  ImportScannerFpc = 'FPC';
  ImportScannerMake = 'make';
  ImportScannerShowAll = 'Show all';

function ChildElement(AParent: TDOMNode;
  const AName: string): TDOMElement;
var
  Node: TDOMNode;
begin
  Result := nil;
  if not Assigned(AParent) then
    Exit;
  Node := AParent.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and (Node.NodeName = AName) then
      Exit(TDOMElement(Node));
    Node := Node.NextSibling;
  end;
end;

function LeafValue(AParent: TDOMNode; const AName: string): string;
var
  Leaf: TDOMElement;
begin
  Result := '';
  Leaf := ChildElement(ChildElement(AParent, AName), 'Value');
  if Assigned(Leaf) then
    Result := Leaf.GetAttribute('Value');
end;

function FlagIsTrue(const AValue: string): Boolean;
begin
  Result := SameText(AValue, 'True') or (AValue = '1');
end;

function AttributeText(AElement: TDOMElement;
  const AName: string): string;
begin
  Result := '';
  if Assigned(AElement) then
    Result := AElement.GetAttribute(AName);
end;

procedure CollectValues(AContainer: TDOMElement;
  out AValues: TTyImportStrings);
var
  Counted: string;
  Node: TDOMNode;
begin
  SetLength(AValues, 0);
  if not Assigned(AContainer) then
    Exit;
  Node := AContainer.FirstChild;
  while Assigned(Node) do
  begin
    if Node.NodeType = ELEMENT_NODE then
    begin
      Counted := TDOMElement(Node).GetAttribute('Value');
      if Counted <> '' then
      begin
        SetLength(AValues, Length(AValues) + 1);
        AValues[High(AValues)] := Counted;
      end;
    end;
    Node := Node.NextSibling;
  end;
end;

function SplitArguments(const ALine: string): TProcessArguments;
var
  Current: string;
  InQuotes: Boolean;
  Position: Integer;
begin
  SetLength(Result, 0);
  Current := '';
  InQuotes := False;
  Position := 1;
  while Position <= Length(ALine) do
  begin
    if ALine[Position] = '"' then
      InQuotes := not InQuotes
    else if not InQuotes and (ALine[Position] <= ' ') then
    begin
      if Current <> '' then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Current;
        Current := '';
      end;
    end
    else
      Current := Current + ALine[Position];
    Inc(Position);
  end;
  if Current <> '' then
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Current;
  end;
end;

function MacroReferenceAt(const AText: string; APosition: Integer;
  out AReference: string): Boolean;
var
  Cursor: Integer;
begin
  Result := False;
  AReference := '';
  if (APosition < 1) or (APosition > Length(AText)) or
    (AText[APosition] <> '$') then
    Exit;
  Cursor := APosition + 1;
  if (Cursor <= Length(AText)) and (AText[Cursor] = '(') then
  begin
    Inc(Cursor);
    while (Cursor <= Length(AText)) and (AText[Cursor] <> ')') do
      Inc(Cursor);
    if Cursor > Length(AText) then
      Exit;
    AReference := Copy(AText, APosition, Cursor - APosition + 1);
    Exit(True);
  end;
  if (Cursor > Length(AText)) or not (AText[Cursor] in ['A'..'Z', 'a'..'z',
    '_']) then
    Exit;
  while (Cursor <= Length(AText)) and (AText[Cursor] in ['A'..'Z', 'a'..'z',
    '0'..'9', '_']) do
    Inc(Cursor);
  if (Cursor <= Length(AText)) and (AText[Cursor] = '(') then
  begin
    Inc(Cursor);
    while (Cursor <= Length(AText)) and (AText[Cursor] <> ')') do
      Inc(Cursor);
    if Cursor > Length(AText) then
      Exit;
    Inc(Cursor);
  end;
  AReference := Copy(AText, APosition, Cursor - APosition);
  Result := True;
end;

procedure NoteMacroReferences(const ATitle, AText: string;
  var ASeen: TTyImportStrings; var AReport: TTyImportReport);
var
  Index, Position: Integer;
  Reference: string;
begin
  Position := 1;
  while Position <= Length(AText) do
  begin
    if MacroReferenceAt(AText, Position, Reference) then
    begin
      Index := 0;
      while (Index < Length(ASeen)) and (ASeen[Index] <> Reference) do
        Inc(Index);
      if Index = Length(ASeen) then
      begin
        SetLength(ASeen, Length(ASeen) + 1);
        ASeen[High(ASeen)] := Reference;
        SetLength(AReport.ReviewItems, Length(AReport.ReviewItems) + 1);
        AReport.ReviewItems[High(AReport.ReviewItems)] :=
          'Tool "' + ATitle + '": macro reference "' + Reference +
          '" needs manual review';
      end;
      Position := Position + Length(Reference);
    end
    else
      Inc(Position);
  end;
end;

procedure NoteReview(const ATitle, AText: string;
  var AReport: TTyImportReport);
begin
  SetLength(AReport.ReviewItems, Length(AReport.ReviewItems) + 1);
  AReport.ReviewItems[High(AReport.ReviewItems)] :=
    'Tool "' + ATitle + '": ' + AText + ' needs manual review';
end;

function ScannerIsKnown(const AToken: string): Boolean;
begin
  Result := (AToken = ImportScannerFpc) or (AToken = ImportScannerMake) or
    (AToken = ImportScannerShowAll);
end;

procedure ImportScanners(AToolElement: TDOMElement; AVersion: Integer;
  const ATitle: string; var AImported: TTyImportedTool;
  var AReport: TTyImportReport);
var
  Index: Integer;
  Tokens: TTyImportStrings;
begin
  SetLength(AImported.Scanners, 0);
  if AVersion < 3 then
  begin
    if FlagIsTrue(LeafValue(AToolElement, 'ScanOutputForFPCMessages')) then
    begin
      SetLength(AImported.Scanners, 1);
      AImported.Scanners[0] := ImportScannerFpc;
    end;
    if FlagIsTrue(LeafValue(AToolElement, 'ScanOutputForMakeMessages')) then
    begin
      SetLength(AImported.Scanners, Length(AImported.Scanners) + 1);
      AImported.Scanners[High(AImported.Scanners)] := ImportScannerMake;
    end;
    if FlagIsTrue(LeafValue(AToolElement, 'ShowAllOutput')) then
    begin
      SetLength(AImported.Scanners, Length(AImported.Scanners) + 1);
      AImported.Scanners[High(AImported.Scanners)] := ImportScannerShowAll;
    end;
    Exit;
  end;
  CollectValues(ChildElement(AToolElement, 'Scanners'), Tokens);
  for Index := 0 to High(Tokens) do
    if ScannerIsKnown(Tokens[Index]) then
    begin
      SetLength(AImported.Scanners, Length(AImported.Scanners) + 1);
      AImported.Scanners[High(AImported.Scanners)] := Tokens[Index];
    end
    else
      NoteReview(ATitle, 'scanner "' + Tokens[Index] + '"', AReport);
end;

procedure ImportTool(AToolElement: TDOMElement; AVersion: Integer;
  var AReport: TTyImportReport);
var
  CommandLine, Executable, HideWindowValue, Title, WorkDirectory: string;
  HideWindow, ShowConsole: Boolean;
  Imported: TTyImportedTool;
  Seen: TTyImportStrings;
begin
  Imported := Default(TTyImportedTool);
  Title := LeafValue(AToolElement, 'Title');
  Executable := LeafValue(AToolElement, 'Filename');
  CommandLine := LeafValue(AToolElement, 'CmdLineParams');
  WorkDirectory := LeafValue(AToolElement, 'WorkingDirectory');
  Imported.Tool.Name := Title;
  Imported.Tool.Title := Title;
  Imported.Tool.Executable := Executable;
  Imported.Tool.Arguments := SplitArguments(CommandLine);
  Imported.Tool.WorkingDirectory := WorkDirectory;
  ShowConsole := FlagIsTrue(LeafValue(AToolElement, 'ShowConsole'));
  Imported.Tool.Detached := not ShowConsole;
  HideWindowValue := LeafValue(AToolElement, 'HideWindow');
  HideWindow := (HideWindowValue = '') or FlagIsTrue(HideWindowValue);
  if not ShowConsole and not HideWindow then
    NoteReview(Title, 'visible window', AReport);
  SetLength(Seen, 0);
  NoteMacroReferences(Title, Executable, Seen, AReport);
  NoteMacroReferences(Title, CommandLine, Seen, AReport);
  NoteMacroReferences(Title, WorkDirectory, Seen, AReport);
  CollectValues(ChildElement(AToolElement, 'EnvironmentOverrides'),
    Imported.Environment);
  ImportScanners(AToolElement, AVersion, Title, Imported, AReport);
  SetLength(AReport.Tools, Length(AReport.Tools) + 1);
  AReport.Tools[High(AReport.Tools)] := Imported;
end;

function TryImportExtTools(const ADocument: string;
  out AReport: TTyImportReport; out AError: string): Boolean;
var
  CountElement: TDOMElement;
  CountText: string;
  Declared, Index, Version: Integer;
  Document: TXMLDocument;
  Stream: TStringStream;
  ToolElement: TDOMElement;
begin
  AReport := Default(TTyImportReport);
  AError := '';
  Result := False;
  Document := nil;
  Stream := TStringStream.Create(ADocument);
  try
    try
      ReadXMLFile(Document, Stream);
    except
      on E: Exception do
      begin
        AError := 'The external-tool document is not well-formed XML: ' +
          E.Message;
        Exit;
      end;
    end;
    if not Assigned(Document) or not Assigned(Document.DocumentElement) then
    begin
      AError := 'The external-tool document names no root element';
      Exit;
    end;
    CountElement := ChildElement(Document.DocumentElement, 'Count');
    if not Assigned(CountElement) then
      Exit(True);
    CountText := CountElement.GetAttribute('Value');
    Declared := StrToIntDef(CountText, -1);
    if Declared < 0 then
    begin
      AError := 'The external-tool document names an unreadable tool count: ' +
        CountText;
      Exit;
    end;
    Version := StrToIntDef(AttributeText(ChildElement(
      Document.DocumentElement, 'Version'), 'Value'), 0);
    for Index := 1 to Declared do
    begin
      ToolElement := ChildElement(Document.DocumentElement,
        'Tool' + IntToStr(Index));
      if not Assigned(ToolElement) then
      begin
        AError := 'The external-tool document is missing Tool' +
          IntToStr(Index) + ' of ' + IntToStr(Declared) + ' declared';
        Exit;
      end;
      ImportTool(ToolElement, Version, AReport);
    end;
  finally
    Stream.Free;
    Document.Free;
  end;
  Result := True;
end;

end.
