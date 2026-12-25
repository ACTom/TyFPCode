unit tyfpcode.vcs.merge;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.encodings, tyfpcode.vcs.snapshot,
  tyfpcode.core.documentstore,
  tyfpcode.vcs.gitprovider;

type
  TTyMergeFileKind = (mkText, mkPas, mkLfm);

  TTyMergeModule = record
    Name: UTF8String;
    Paths: array of UTF8String;
  end;

  TTyMergeModuleArray = array of TTyMergeModule;

  TTyMergeSession = class
  private
    FBase: UTF8String;
    FCoding: TTyTextCoding;
    FForeign: Boolean;
    FOpened: UTF8String;
    FOurs: UTF8String;
    FProvider: TTyGitProvider;
    FResult: UTF8String;
    FHasResult: Boolean;
    FPath: UTF8String;
    FSnapshot: TTyRepositorySnapshot;
    FStore: TTyDocumentStore;
    FTheirs: UTF8String;
    function CodingOfFile: TTyTextCoding;
    function InUtf8(const ABytes: RawByteString): UTF8String;
    function AbsoluteForResult(out AAbsolute: string;
      out AError: string): Boolean;
    function ReadCurrentText(const AAbsolute: string; AStored: Integer;
      out AText: UnicodeString; out ABaseVersion: QWord;
      out AError: string): Boolean;
    function WriteResultText(const AAbsolute: string; AStored: Integer;
      const ACurrent: UnicodeString; ABaseVersion: QWord;
      out AError: string): Boolean;
    function WriteValidatedResult(out AError: string): Boolean;
    function StageResult(out AError: string): Boolean;
    function StageAndCommit(const AMessage: UnicodeString;
      out AError: string): Boolean;
  public
    constructor Create(AProvider: TTyGitProvider; AStore: TTyDocumentStore;
      const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
      const ABase, AOurs, ATheirs: UTF8String);
    function UpdateResult(const AText: UTF8String): Boolean;
    procedure StartFromConflictedFile;
    function ResultModified: Boolean;
    function Resolve(const AMessage: UnicodeString;
      out AError: string): Boolean;
    function ResolveAndStage(out AError: string): Boolean;
    function FullPath: string;
    property Path: UTF8String read FPath;
    property Base: UTF8String read FBase;
    property Ours: UTF8String read FOurs;
    property Theirs: UTF8String read FTheirs;
    property ResultText: UTF8String read FResult;
    property HasResult: Boolean read FHasResult;
  end;

function MergeFileKindForPath(const APath: UTF8String): TTyMergeFileKind;
function HasConflictMarkers(const AText: UTF8String): Boolean;
function TryParsePasResult(const AText: UTF8String;
  out ADetail: string): Boolean;
function TryParseLfmResult(const AText: UTF8String;
  out ADetail: string): Boolean;
function GroupMergeConflicts(
  const APaths: array of UTF8String): TTyMergeModuleArray;

implementation

uses
  tyfpcode.core.document, tyfpcode.core.workspaceedit,
  tyfpcode.vcs.registry;

type
  TTyPasToken = record
    Text: UTF8String;
    Position: Integer;
  end;

  TTyPasTokens = array of TTyPasToken;

function MergeFileKindForPath(const APath: UTF8String): TTyMergeFileKind;
var
  Extension: string;
begin
  Extension := LowerCase(ExtractFileExt(string(APath)));
  if Extension = '.pas' then
    Exit(mkPas);
  if Extension = '.lfm' then
    Exit(mkLfm);
  Result := mkText;
end;

function HasConflictMarkers(const AText: UTF8String): Boolean;
var
  I, Start: Integer;
  Line: UTF8String;
begin
  Start := 1;
  for I := 1 to Length(AText) + 1 do
    if (I > Length(AText)) or (AText[I] = #10) then
    begin
      Line := Copy(AText, Start, I - Start);
      Start := I + 1;
      if (Length(Line) > 0) and (Line[Length(Line)] = #13) then
        Delete(Line, Length(Line), 1);
      if Copy(Line, 1, 7) = '<<<<<<<' then
        Exit(True);
      if Copy(Line, 1, 7) = '>>>>>>>' then
        Exit(True);
      if Copy(Line, 1, 7) = '|||||||' then
        Exit(True);
      if Line = '=======' then
        Exit(True);
    end;
  Result := False;
end;

function StripPascal(const AText: UTF8String; out ACleaned: UTF8String;
  out ADetail: string): Boolean;
var
  I: Integer;
begin
  ACleaned := AText;
  UniqueString(ACleaned);
  I := 1;
  while I <= Length(ACleaned) do
  begin
    if (ACleaned[I] = '/') and (I < Length(ACleaned)) and
      (ACleaned[I + 1] = '/') then
    begin
      while (I <= Length(ACleaned)) and (ACleaned[I] <> #10) do
      begin
        ACleaned[I] := ' ';
        Inc(I);
      end;
    end
    else if ACleaned[I] = '{' then
    begin
      ACleaned[I] := ' ';
      Inc(I);
      while (I <= Length(ACleaned)) and (ACleaned[I] <> '}') do
      begin
        if ACleaned[I] <> #10 then
          ACleaned[I] := ' ';
        Inc(I);
      end;
      if I > Length(ACleaned) then
      begin
        ADetail := 'unterminated comment';
        Exit(False);
      end;
      ACleaned[I] := ' ';
      Inc(I);
    end
    else if (ACleaned[I] = '(') and (I < Length(ACleaned)) and
      (ACleaned[I + 1] = '*') then
    begin
      ACleaned[I] := ' ';
      ACleaned[I + 1] := ' ';
      Inc(I, 2);
      while (I <= Length(ACleaned)) and not ((ACleaned[I] = '*') and
        (I < Length(ACleaned)) and (ACleaned[I + 1] = ')')) do
      begin
        if ACleaned[I] <> #10 then
          ACleaned[I] := ' ';
        Inc(I);
      end;
      if I >= Length(ACleaned) then
      begin
        ADetail := 'unterminated comment';
        Exit(False);
      end;
      ACleaned[I] := ' ';
      ACleaned[I + 1] := ' ';
      Inc(I, 2);
    end
    else if ACleaned[I] = '''' then
    begin
      ACleaned[I] := ' ';
      Inc(I);
      while True do
      begin
        if I > Length(ACleaned) then
        begin
          ADetail := 'unterminated string';
          Exit(False);
        end;
        if ACleaned[I] = #10 then
        begin
          ADetail := 'unterminated string';
          Exit(False);
        end;
        if ACleaned[I] = '''' then
        begin
          ACleaned[I] := ' ';
          Inc(I);
          if (I <= Length(ACleaned)) and (ACleaned[I] = '''') then
          begin
            ACleaned[I] := ' ';
            Inc(I);
            Continue;
          end;
          Break;
        end;
        ACleaned[I] := ' ';
        Inc(I);
      end;
    end
    else if ACleaned[I] = '}' then
    begin
      ADetail := 'unexpected }';
      Exit(False);
    end
    else
      Inc(I);
  end;
  ADetail := '';
  Result := True;
end;

procedure CollectPasTokens(const ACleaned: UTF8String;
  out ATokens: TTyPasTokens);
var
  Cursor, Start: Integer;
  Token: TTyPasToken;
begin
  SetLength(ATokens, 0);
  Cursor := 1;
  while Cursor <= Length(ACleaned) do
  begin
    if ACleaned[Cursor] in ['A'..'Z', 'a'..'z', '_'] then
    begin
      Start := Cursor;
      while (Cursor <= Length(ACleaned)) and
        (ACleaned[Cursor] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
        Inc(Cursor);
      Token.Text := LowerCase(Copy(ACleaned, Start, Cursor - Start));
      Token.Position := Start;
      SetLength(ATokens, Length(ATokens) + 1);
      ATokens[High(ATokens)] := Token;
    end
    else
      Inc(Cursor);
  end;
end;

function ClassOpensBlock(const ATokens: TTyPasTokens;
  AIndex: Integer): Boolean;
var
  Next: UTF8String;
begin
  if AIndex >= High(ATokens) then
    Exit(True);
  Next := ATokens[AIndex + 1].Text;
  if Next = 'function' then
    Exit(False);
  if Next = 'procedure' then
    Exit(False);
  if Next = 'constructor' then
    Exit(False);
  if Next = 'destructor' then
    Exit(False);
  if Next = 'var' then
    Exit(False);
  if Next = 'const' then
    Exit(False);
  if Next = 'type' then
    Exit(False);
  if Next = 'property' then
    Exit(False);
  if Next = 'operator' then
    Exit(False);
  if Next = 'of' then
    Exit(False);
  Result := True;
end;

function TrailingUnitEnd(const ACleaned: UTF8String;
  AAfter: Integer): Boolean;
var
  Cursor: Integer;
begin
  Cursor := AAfter;
  while (Cursor <= Length(ACleaned)) and
    (ACleaned[Cursor] in [' ', #9, #13, #10]) do
    Inc(Cursor);
  if (Cursor <= Length(ACleaned)) and (ACleaned[Cursor] = '.') then
    Inc(Cursor);
  while (Cursor <= Length(ACleaned)) and
    (ACleaned[Cursor] in [' ', #9, #13, #10]) do
    Inc(Cursor);
  Result := Cursor > Length(ACleaned);
end;

function TryParsePasResult(const AText: UTF8String;
  out ADetail: string): Boolean;
var
  Cleaned: UTF8String;
  Depth, I, Paren, Bracket: Integer;
  Tokens: TTyPasTokens;
begin
  Result := False;
  if not StripPascal(AText, Cleaned, ADetail) then
    Exit(False);
  Paren := 0;
  Bracket := 0;
  for I := 1 to Length(Cleaned) do
  begin
    if Cleaned[I] = '(' then
      Inc(Paren);
    if Cleaned[I] = ')' then
    begin
      Dec(Paren);
      if Paren < 0 then
      begin
        ADetail := 'unbalanced parentheses';
        Exit(False);
      end;
    end;
    if Cleaned[I] = '[' then
      Inc(Bracket);
    if Cleaned[I] = ']' then
    begin
      Dec(Bracket);
      if Bracket < 0 then
      begin
        ADetail := 'unbalanced brackets';
        Exit(False);
      end;
    end;
  end;
  if Paren <> 0 then
  begin
    ADetail := 'unbalanced parentheses';
    Exit(False);
  end;
  if Bracket <> 0 then
  begin
    ADetail := 'unbalanced brackets';
    Exit(False);
  end;
  CollectPasTokens(Cleaned, Tokens);
  Depth := 0;
  for I := 0 to High(Tokens) do
  begin
    if Tokens[I].Text = 'end' then
    begin
      if Depth = 0 then
      begin
        if TrailingUnitEnd(Cleaned,
          Tokens[I].Position + Length(Tokens[I].Text)) then
          Continue;
        ADetail := 'unexpected end';
        Exit(False);
      end;
      Dec(Depth);
    end
    else if Tokens[I].Text = 'begin' then
      Inc(Depth)
    else if Tokens[I].Text = 'try' then
      Inc(Depth)
    else if Tokens[I].Text = 'case' then
      Inc(Depth)
    else if Tokens[I].Text = 'record' then
      Inc(Depth)
    else if Tokens[I].Text = 'asm' then
      Inc(Depth)
    else if Tokens[I].Text = 'object' then
      Inc(Depth)
    else if (Tokens[I].Text = 'class') and ClassOpensBlock(Tokens, I) then
      Inc(Depth);
  end;
  if Depth <> 0 then
  begin
    ADetail := 'unbalanced begin/end';
    Exit(False);
  end;
  ADetail := '';
  Result := True;
end;

function StripLfmStrings(const AText: UTF8String; out ACleaned: UTF8String;
  out ADetail: string): Boolean;
var
  I: Integer;
begin
  ACleaned := AText;
  UniqueString(ACleaned);
  I := 1;
  while I <= Length(ACleaned) do
  begin
    if ACleaned[I] = '''' then
    begin
      ACleaned[I] := ' ';
      Inc(I);
      while True do
      begin
        if I > Length(ACleaned) then
        begin
          ADetail := 'unterminated string';
          Exit(False);
        end;
        if ACleaned[I] = #10 then
        begin
          ADetail := 'unterminated string';
          Exit(False);
        end;
        if ACleaned[I] = '''' then
        begin
          ACleaned[I] := ' ';
          Inc(I);
          if (I <= Length(ACleaned)) and (ACleaned[I] = '''') then
          begin
            ACleaned[I] := ' ';
            Inc(I);
            Continue;
          end;
          Break;
        end;
        ACleaned[I] := ' ';
        Inc(I);
      end;
    end
    else
      Inc(I);
  end;
  ADetail := '';
  Result := True;
end;

function LfmFirstWord(const ALine: UTF8String): UTF8String;
var
  I: Integer;
begin
  I := 1;
  while (I <= Length(ALine)) and (ALine[I] in [' ', #9]) do
    Inc(I);
  Result := '';
  while (I <= Length(ALine)) and not (ALine[I] in [' ', #9, ':']) do
  begin
    Result := Result + LowerCase(ALine[I]);
    Inc(I);
  end;
end;

function LfmCloses(const AWord: UTF8String): Boolean;
begin
  if AWord = 'end' then
    Exit(True);
  if Copy(AWord, 1, 3) <> 'end' then
    Exit(False);
  if Length(AWord) = 3 then
    Exit(True);
  Result := AWord[4] in ['>', ';', '.'];
end;

function TryParseLfmResult(const AText: UTF8String;
  out ADetail: string): Boolean;
var
  Cleaned: UTF8String;
  Depth, I, Paren, Start: Integer;
  Line, Word: UTF8String;
begin
  Result := False;
  if not StripLfmStrings(AText, Cleaned, ADetail) then
    Exit(False);
  Paren := 0;
  for I := 1 to Length(Cleaned) do
  begin
    if Cleaned[I] = '(' then
      Inc(Paren);
    if Cleaned[I] = ')' then
    begin
      Dec(Paren);
      if Paren < 0 then
      begin
        ADetail := 'unbalanced parentheses';
        Exit(False);
      end;
    end;
  end;
  if Paren <> 0 then
  begin
    ADetail := 'unbalanced parentheses';
    Exit(False);
  end;
  Depth := 0;
  Start := 1;
  for I := 1 to Length(Cleaned) + 1 do
    if (I > Length(Cleaned)) or (Cleaned[I] = #10) then
    begin
      Line := Copy(Cleaned, Start, I - Start);
      Start := I + 1;
      if (Length(Line) > 0) and (Line[Length(Line)] = #13) then
        Delete(Line, Length(Line), 1);
      while (Length(Line) > 0) and (Line[1] in [' ', #9]) do
        Delete(Line, 1, 1);
      if Line = '' then
        Continue;
      Word := LfmFirstWord(Line);
      if (Word = 'object') or (Word = 'inherited') or (Word = 'inline') then
      begin
        if Pos(':', Line) = 0 then
        begin
          ADetail := 'object header without type';
          Exit(False);
        end;
        Inc(Depth);
      end
      else if LowerCase(Line) = 'item' then
        Inc(Depth)
      else if LfmCloses(Word) then
      begin
        if Depth = 0 then
        begin
          ADetail := 'unexpected end';
          Exit(False);
        end;
        Dec(Depth);
      end;
    end;
  if Depth <> 0 then
  begin
    ADetail := 'unbalanced object/end';
    Exit(False);
  end;
  ADetail := '';
  Result := True;
end;

function MergeModuleKey(const APath: UTF8String; out AName: UTF8String;
  out ARad: Boolean): UTF8String;
var
  Base, Directory, Extension: string;
begin
  Extension := LowerCase(ExtractFileExt(string(APath)));
  ARad := (Extension = '.pas') or (Extension = '.lfm');
  if not ARad then
  begin
    AName := APath;
    Result := 'f:' + LowerCase(string(APath));
    Exit;
  end;
  Directory := LowerCase(ExtractFilePath(string(APath)));
  Base := ChangeFileExt(ExtractFileName(string(APath)), '');
  AName := UTF8String(Base);
  Result := 'm:' + Directory + #0 + LowerCase(Base);
end;

function GroupMergeConflicts(
  const APaths: array of UTF8String): TTyMergeModuleArray;
var
  I, ModuleIndex: Integer;
  Key, Name: UTF8String;
  Keys: array of UTF8String;
  IsRad: Boolean;
  Found: Integer;
begin
  Result := nil;
  SetLength(Keys, 0);
  for I := 0 to High(APaths) do
  begin
    Key := MergeModuleKey(APaths[I], Name, IsRad);
    Found := -1;
    for ModuleIndex := 0 to High(Keys) do
      if Keys[ModuleIndex] = Key then
      begin
        Found := ModuleIndex;
        Break;
      end;
    if Found < 0 then
    begin
      Found := Length(Keys);
      SetLength(Keys, Found + 1);
      Keys[Found] := Key;
      SetLength(Result, Found + 1);
      Result[Found].Name := Name;
      SetLength(Result[Found].Paths, 0);
    end;
    ModuleIndex := Length(Result[Found].Paths);
    SetLength(Result[Found].Paths, ModuleIndex + 1);
    Result[Found].Paths[ModuleIndex] := APaths[I];
  end;
end;

function BytesOfFile(const APath: string;
  out ABytes: RawByteString): Boolean;
var
  Stream: TFileStream;
begin
  ABytes := '';
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(ABytes, Stream.Size);
      if ABytes <> '' then
        Stream.ReadBuffer(ABytes[1], Length(ABytes));
    finally
      Stream.Free;
    end;
    Result := True;
  except
    on E: Exception do
      Result := False;
  end;
end;

function TTyMergeSession.CodingOfFile: TTyTextCoding;
var
  Bytes, Side: RawByteString;
  Stored: Integer;
begin
  Stored := -1;
  if Assigned(FStore) then
    Stored := FStore.IndexOfPath(FullPath);
  if (Stored >= 0) and Assigned(FStore.Documents[Stored]) and
    (FStore.Documents[Stored].Coding.Encoding <> teUnsupported) then
    Exit(FStore.Documents[Stored].Coding);
  if BytesOfFile(FullPath, Bytes) then
  begin
    Result := DetectCoding(Bytes, FallbackCodePage);
    if Result.Encoding <> teUnsupported then
      Exit;
  end;
  for Side in TStringArray.Create(string(FOurs), string(FTheirs)) do
  begin
    Result := DetectCoding(Side, FallbackCodePage);
    if Result.Encoding <> teUnsupported then
      Exit;
  end;
end;

function TTyMergeSession.InUtf8(const ABytes: RawByteString): UTF8String;
var
  Text: UnicodeString;
begin
  if TryKeepCoding(ABytes, FCoding, Text) then
    Exit(UTF8Encode(Text));
  FForeign := True;
  Result := UTF8String(ABytes);
end;

constructor TTyMergeSession.Create(AProvider: TTyGitProvider;
  AStore: TTyDocumentStore; const ASnapshot: TTyRepositorySnapshot;
  const APath: UTF8String; const ABase, AOurs, ATheirs: UTF8String);
begin
  inherited Create;
  FProvider := AProvider;
  FStore := AStore;
  FSnapshot := ASnapshot;
  FPath := APath;
  FBase := ABase;
  FOurs := AOurs;
  FTheirs := ATheirs;
  FCoding := CodingOfFile;
  FBase := InUtf8(ABase);
  FOurs := InUtf8(AOurs);
  FTheirs := InUtf8(ATheirs);
  FHasResult := False;
end;

function TTyMergeSession.UpdateResult(const AText: UTF8String): Boolean;
begin
  FResult := AText;
  FHasResult := True;
  Result := True;
end;

procedure TTyMergeSession.StartFromConflictedFile;
var
  Raw: RawByteString;
begin
  if BytesOfFile(FullPath, Raw) then
    UpdateResult(InUtf8(Raw))
  else
    UpdateResult(FOurs);
  FOpened := FResult;
end;

function TTyMergeSession.ResultModified: Boolean;
begin
  Result := FHasResult and
    (StringReplace(string(FResult), #13#10, #10, [rfReplaceAll]) <>
    StringReplace(string(FOpened), #13#10, #10, [rfReplaceAll]));
end;

function TTyMergeSession.AbsoluteForResult(out AAbsolute: string;
  out AError: string): Boolean;
begin
  Result := False;
  if not Assigned(FProvider) then
  begin
    AError := 'the merge session has no provider for ' + string(FPath);
    Exit;
  end;
  if not Assigned(FSnapshot) then
  begin
    AError := 'the merge session has no repository snapshot for ' +
      string(FPath);
    Exit;
  end;
  if not SameText(FSnapshot.Root, FProvider.Root) then
  begin
    AError := 'the snapshot belongs to another repository: ' +
      FSnapshot.Root;
    Exit;
  end;
  AAbsolute := IncludeTrailingPathDelimiter(FProvider.Root) +
    StringReplace(string(FPath), '/', string(PathDelim), [rfReplaceAll]);
  AError := '';
  Result := True;
end;

function TTyMergeSession.ReadCurrentText(const AAbsolute: string;
  AStored: Integer; out AText: UnicodeString; out ABaseVersion: QWord;
  out AError: string): Boolean;
var
  Document: TTyDocument;
begin
  Result := False;
  if (AStored >= 0) and Assigned(FStore) and
    Assigned(FStore.Documents[AStored]) then
  begin
    AText := FStore.Documents[AStored].Text;
    ABaseVersion := FStore.Documents[AStored].Version;
    AError := '';
    Exit(True);
  end;
  try
    Document := TTyDocument.Load(AAbsolute);
  except
    on E: Exception do
    begin
      AError := 'the merge path could not be read: ' + AAbsolute;
      Exit(False);
    end;
  end;
  try
    if Document.Encoding = teUnsupported then
    begin
      AError := 'the merge path has an unsupported encoding: ' + AAbsolute;
      Exit(False);
    end;
    AText := Document.Text;
  finally
    Document.Free;
  end;
  ABaseVersion := 0;
  AError := '';
  Result := True;
end;

function TTyMergeSession.WriteResultText(const AAbsolute: string;
  AStored: Integer; const ACurrent: UnicodeString; ABaseVersion: QWord;
  out AError: string): Boolean;
var
  Edit: TTyWorkspaceEdit;
  LostAt: Integer;
  Raw: RawByteString;
  Stream: TFileStream;
  Transaction: TTyWorkspaceEditTransaction;
begin
  Result := False;
  if (ACurrent = '') and
    (UnicodeString(UTF8Decode(FResult)) = '') then
  begin
    AError := '';
    Exit(True);
  end;
  if ACurrent <> '' then
  begin
    Transaction := TTyWorkspaceEditTransaction.Create(FStore);
    try
      Edit := Default(TTyWorkspaceEdit);
      SetLength(Edit.Files, 1);
      Edit.Files[0].Path := AAbsolute;
      Edit.Files[0].BaseVersion := ABaseVersion;
      SetLength(Edit.Files[0].Spans, 1);
      Edit.Files[0].Spans[0].Offset := 1;
      Edit.Files[0].Spans[0].Length := Length(ACurrent);
      Edit.Files[0].Spans[0].ExpectedText := ACurrent;
      Edit.Files[0].Spans[0].Replacement :=
        UnicodeString(UTF8Decode(FResult));
      if not Transaction.Commit(Edit, AError) then
        Exit(False);
    finally
      Transaction.Free;
    end;
    if AStored >= 0 then
      try
        FStore.Documents[AStored].SaveOverwritingExternalChanges;
      except
        on E: Exception do
        begin
          AError := E.Message;
          Exit(False);
        end;
      end;
    AError := '';
    Exit(True);
  end;
  if AStored >= 0 then
    try
      FStore.Documents[AStored].ReplaceText(
        UnicodeString(UTF8Decode(FResult)));
      FStore.Documents[AStored].SaveOverwritingExternalChanges;
    except
      on E: Exception do
      begin
        AError := E.Message;
        Exit(False);
      end;
    end
  else
  begin
    if not TryEncodeText(UTF8Decode(FResult), FCoding, Raw, LostAt) then
    begin
      AError := 'the encoding of the file has no place for a character of ' +
        'the merge result: ' + AAbsolute;
      Exit(False);
    end;
    try
      Stream := TFileStream.Create(AAbsolute, fmCreate);
      try
        if Length(Raw) > 0 then
          Stream.WriteBuffer(Raw[1], Length(Raw));
      finally
        Stream.Free;
      end;
    except
      on E: Exception do
      begin
        AError := 'the merge path could not be written: ' + AAbsolute;
        Exit(False);
      end;
    end;
  end;
  AError := '';
  Result := True;
end;

function TTyMergeSession.StageResult(out AError: string): Boolean;
var
  Fresh: TTyRepositorySnapshot;
  Reason: string;
  Repository: TTyGitRepository;
begin
  Result := False;
  Repository := TTyGitRepository.Create(FProvider.Root,
    FProvider.GitExecutable);
  try
    Fresh := Repository.Refresh(Reason);
    if not Assigned(Fresh) then
    begin
      AError := Reason;
      Exit(False);
    end;
    if not FProvider.Stage(Fresh, StageFileSelection(FPath), AError) then
      Exit(False);
  finally
    Repository.Free;
  end;
  AError := '';
  Result := True;
end;

function TTyMergeSession.StageAndCommit(const AMessage: UnicodeString;
  out AError: string): Boolean;
var
  Fresh: TTyRepositorySnapshot;
  Reason: string;
  Repository: TTyGitRepository;
begin
  Result := False;
  if not StageResult(AError) then
    Exit(False);
  Repository := TTyGitRepository.Create(FProvider.Root,
    FProvider.GitExecutable);
  try
    Fresh := Repository.Refresh(Reason);
    if not Assigned(Fresh) then
    begin
      AError := Reason;
      Exit(False);
    end;
    if not FProvider.Commit(Fresh, AMessage, AError) then
      Exit(False);
  finally
    Repository.Free;
  end;
  AError := '';
  Result := True;
end;

function TTyMergeSession.WriteValidatedResult(
  out AError: string): Boolean;
var
  Absolute: string;
  BaseVersion: QWord;
  CurrentText: UnicodeString;
  Detail: string;
  Stored: Integer;
begin
  Result := False;
  if not FHasResult then
  begin
    AError := 'the merge result has not been supplied for ' + string(FPath);
    Exit;
  end;
  if FForeign then
  begin
    AError := 'a side of the merge is not in the encoding of the file: ' +
      string(FPath);
    Exit;
  end;
  if HasConflictMarkers(FResult) then
  begin
    AError := 'the merge result still carries conflict markers: ' +
      string(FPath);
    Exit;
  end;
  if MergeFileKindForPath(FPath) = mkPas then
    if not TryParsePasResult(FResult, Detail) then
    begin
      AError := 'the merge result cannot be parsed: ' + Detail + ' in ' +
        string(FPath);
      Exit;
    end;
  if MergeFileKindForPath(FPath) = mkLfm then
    if not TryParseLfmResult(FResult, Detail) then
    begin
      AError := 'the merge result cannot be parsed: ' + Detail + ' in ' +
        string(FPath);
      Exit;
    end;
  if not AbsoluteForResult(Absolute, AError) then
    Exit;
  Stored := -1;
  if Assigned(FStore) then
    Stored := FStore.IndexOfPath(Absolute);
  if (Stored >= 0) and Assigned(FStore.Documents[Stored]) and
    FStore.Documents[Stored].Modified then
  begin
    AError := 'the document has unsaved changes: ' + Absolute;
    Exit;
  end;
  if not ReadCurrentText(Absolute, Stored, CurrentText, BaseVersion,
    AError) then
    Exit;
  Result := WriteResultText(Absolute, Stored, CurrentText, BaseVersion,
    AError);
end;

function TTyMergeSession.Resolve(const AMessage: UnicodeString;
  out AError: string): Boolean;
begin
  Result := False;
  if not WriteValidatedResult(AError) then
    Exit;
  Result := StageAndCommit(AMessage, AError);
end;

function TTyMergeSession.ResolveAndStage(out AError: string): Boolean;
begin
  Result := False;
  if not WriteValidatedResult(AError) then
    Exit;
  Result := StageResult(AError);
end;

function TTyMergeSession.FullPath: string;
begin
  Result := StringReplace(string(FPath), '/', string(PathDelim),
    [rfReplaceAll]);
  if Assigned(FProvider) then
    Result := IncludeTrailingPathDelimiter(FProvider.Root) + Result;
end;

end.
