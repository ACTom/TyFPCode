unit tyfpcode.vcs.gitlog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  GitLogFormat = '--format=%x1e%H%x1f%h%x1f%an%x1f%at%x1f%D%x1f%P%x1f%s';
  GitRefFormat = '--format=%(refname)%1f%(HEAD)%1f%(upstream:short)%1f' +
    '%(upstream:track,nobracket)%1f%(committerdate:unix)%1f%(subject)%1f' +
    '%(symref)';
  NoCommitYet = '0000000000000000000000000000000000000000';

type
  TTyCommit = record
    Id: string;
    ShortId: string;
    Author: string;
    Time: TDateTime;
    Refs: string;
    Parents: string;
    Subject: string;
    Path: string;
  end;

  TTyCommits = array of TTyCommit;

  TTyCommitFile = record
    Status: Char;
    Path: string;
    OldPath: string;
  end;

  TTyCommitFiles = array of TTyCommitFile;

  TTyBranch = record
    Name: string;
    Remote: string;
    Upstream: string;
    Track: string;
    Subject: string;
    Time: TDateTime;
    Current: Boolean;
  end;

  TTyBranches = array of TTyBranch;

  TTyBlamedLine = record
    Commit: string;
    Text: UnicodeString;
    StartsBlock: Boolean;
  end;

  TTyBlamedLines = array of TTyBlamedLine;

  TTyBlame = record
    Lines: TTyBlamedLines;
    Commits: TTyCommits;
  end;

function ReadCommits(const AOutput: RawByteString): TTyCommits;
function ReadCommitFiles(const AOutput: RawByteString): TTyCommitFiles;
function ReadBranches(const AOutput: RawByteString): TTyBranches;
function ReadBlame(const AOutput: RawByteString): TTyBlame;
function CommitOf(const ABlame: TTyBlame; const AId: string): TTyCommit;
function IsBranchName(const AName: string): Boolean;

implementation

uses
  DateUtils, tyfpcode.core.encodings;

function TimeOf(const ASeconds: string): TDateTime;
begin
  Result := UniversalTimeToLocal(UnixToDateTime(StrToInt64Def(
    Trim(ASeconds), 0)));
end;

function ReadCommits(const AOutput: RawByteString): TTyCommits;
var
  Block, Files: string;
  Count, Mark: Integer;
  Part: TStringArray;
begin
  Result := nil;
  Count := 0;
  for Block in string(AOutput).Split([#$1E]) do
  begin
    Mark := Pos(#10, Block);
    Files := '';
    if Mark = 0 then
      Part := Block.Split([#$1F])
    else
    begin
      Files := Trim(Copy(Block, Mark + 1, MaxInt));
      Part := Copy(Block, 1, Mark - 1).Split([#$1F]);
    end;
    if Length(Part) < 7 then
      Continue;
    if Count = Length(Result) then
      SetLength(Result, Count * 2 + 32);
    Result[Count].Id := Part[0];
    Result[Count].ShortId := Part[1];
    Result[Count].Author := Part[2];
    Result[Count].Time := TimeOf(Part[3]);
    Result[Count].Refs := Part[4];
    Result[Count].Parents := Part[5];
    Result[Count].Subject := string.Join(#$1F, Part, 6, Length(Part) - 6);
    Result[Count].Path := '';
    if Files <> '' then
    begin
      Part := Files.Split([#10]);
      Result[Count].Path := Trim(Part[High(Part)]);
    end;
    Inc(Count);
  end;
  SetLength(Result, Count);
end;

function ReadCommitFiles(const AOutput: RawByteString): TTyCommitFiles;
var
  Index: Integer;
  Part: TStringArray;
begin
  Result := nil;
  Part := string(AOutput).Split([#0]);
  Index := 0;
  while Index + 1 <= High(Part) do
  begin
    Part[Index] := Trim(Part[Index]);
    if Part[Index] = '' then
    begin
      Inc(Index);
      Continue;
    end;
    SetLength(Result, Length(Result) + 1);
    with Result[High(Result)] do
    begin
      Status := Part[Index][1];
      OldPath := '';
      Path := Part[Index + 1];
      if (Status in ['R', 'C']) and (Index + 2 <= High(Part)) then
      begin
        OldPath := Path;
        Path := Part[Index + 2];
        Inc(Index);
      end;
    end;
    Inc(Index, 2);
  end;
end;

function ReadBranches(const AOutput: RawByteString): TTyBranches;
const
  Local = 'refs/heads/';
  Remote_ = 'refs/remotes/';
var
  Line, Name_: string;
  Part: TStringArray;
begin
  Result := nil;
  for Line in string(AOutput).Split([#10]) do
  begin
    Part := Line.Split([#$1F]);
    if (Length(Part) < 7) or (Trim(Part[6]) <> '') then
      Continue;
    SetLength(Result, Length(Result) + 1);
    with Result[High(Result)] do
    begin
      Name_ := Part[0];
      Remote := '';
      if Copy(Name_, 1, Length(Local)) = Local then
        Name := Copy(Name_, Length(Local) + 1, MaxInt)
      else if Copy(Name_, 1, Length(Remote_)) = Remote_ then
      begin
        Name := Copy(Name_, Length(Remote_) + 1, MaxInt);
        Remote := Copy(Name, 1, Pos('/', Name) - 1);
      end
      else
        Name := Name_;
      Current := Trim(Part[1]) = '*';
      Upstream := Part[2];
      Track := Part[3];
      Time := TimeOf(Part[4]);
      Subject := Part[5];
    end;
  end;
end;

function IsCommitId(const AText: string): Boolean;
var
  Index: Integer;
begin
  Result := Length(AText) >= 40;
  for Index := 1 to 40 do
    if Result and not (AText[Index] in ['0'..'9', 'a'..'f']) then
      Exit(False);
end;

function ReadBlame(const AOutput: RawByteString): TTyBlame;
var
  Commit, Count, Start, Stop: Integer;
  Known: TStringList;
  Line: RawByteString;
  Word, Value: string;

  function CommitAt(const AId: string): Integer;
  var
    At: Integer;
  begin
    if Known.Find(AId, At) then
      Exit(PtrInt(Known.Objects[At]));
    Result := Length(ReadBlame.Commits);
    SetLength(ReadBlame.Commits, Result + 1);
    ReadBlame.Commits[Result] := Default(TTyCommit);
    ReadBlame.Commits[Result].Id := AId;
    ReadBlame.Commits[Result].ShortId := Copy(AId, 1, 8);
    Known.AddObject(AId, TObject(PtrInt(Result)));
  end;

  procedure TakeText;
  var
    Text: UnicodeString;
  begin
    Delete(Line, 1, 1);
    if (Line <> '') and (Line[Length(Line)] = #13) then
      SetLength(Line, Length(Line) - 1);
    if not TryDecodeText(Line, DetectCoding(Line, FallbackCodePage),
      Text) then
      Text := UnicodeString(string(Line));
    if Count = Length(ReadBlame.Lines) then
      SetLength(ReadBlame.Lines, Count * 2 + 256);
    ReadBlame.Lines[Count].Text := Text;
    ReadBlame.Lines[Count].Commit := '';
    if Commit >= 0 then
      ReadBlame.Lines[Count].Commit := ReadBlame.Commits[Commit].Id;
    ReadBlame.Lines[Count].StartsBlock := (Count = 0) or
      (ReadBlame.Lines[Count - 1].Commit <> ReadBlame.Lines[Count].Commit);
    Inc(Count);
  end;

begin
  Result := Default(TTyBlame);
  Count := 0;
  Commit := -1;
  Known := TStringList.Create;
  try
    Known.CaseSensitive := True;
    Known.UseLocale := False;
    Known.Sorted := True;
    Start := 1;
    while Start <= Length(AOutput) do
    begin
      Stop := Start;
      while (Stop <= Length(AOutput)) and (AOutput[Stop] <> #10) do
        Inc(Stop);
      Line := Copy(AOutput, Start, Stop - Start);
      Start := Stop + 1;
      if (Line <> '') and (Line[1] = #9) then
      begin
        TakeText;
        Continue;
      end;
      if IsCommitId(Line) then
      begin
        Commit := CommitAt(Copy(Line, 1, 40));
        Continue;
      end;
      if Commit < 0 then
        Continue;
      Word := Copy(Line, 1, Pos(' ', Line) - 1);
      Value := Trim(Copy(Line, Length(Word) + 2, MaxInt));
      case Word of
        'author': Result.Commits[Commit].Author := Value;
        'author-time': Result.Commits[Commit].Time := TimeOf(Value);
        'summary': Result.Commits[Commit].Subject := Value;
        'filename': Result.Commits[Commit].Path := Value;
      end;
    end;
    SetLength(Result.Lines, Count);
  finally
    Known.Free;
  end;
end;

function IsBranchName(const AName: string): Boolean;
var
  Index: Integer;
begin
  Result := (AName <> '') and not (AName[1] in ['-', '/', '.']) and
    not (AName[Length(AName)] in ['/', '.']) and (AName <> '@') and
    (Pos('..', AName) = 0) and (Pos('//', AName) = 0) and
    (Pos('/.', AName) = 0) and (Pos('@{', AName) = 0) and
    not AName.EndsWith('.lock');
  for Index := 1 to Length(AName) do
    if AName[Index] in [#0..' ', '~', '^', ':', '?', '*', '[', '\', #127] then
      Exit(False);
end;

function CommitOf(const ABlame: TTyBlame; const AId: string): TTyCommit;
begin
  for Result in ABlame.Commits do
    if Result.Id = AId then
      Exit;
  Result := Default(TTyCommit);
end;

end.
