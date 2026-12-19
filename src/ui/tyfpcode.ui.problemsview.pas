unit tyfpcode.ui.problemsview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.build.diagnostics, tyfpcode.core.treesurface,
  tyfpcode.ui.problems;

type
  TTyProblemsFilter = record
    Severities: TCompilerDiagnosticSeverities;
    ProjectOnly, BuildContextOnly, ProducerOnly, LifecycleOnly: Boolean;
    ProducerName, LifecycleName: string;
    Text: string;
  end;

  TTyProblemsContext = record
    ProjectUnits: TStrings;
    ProjectPath, ConfigurationName, TargetCpu, TargetOs, WidgetSet, SubTarget,
      ToolchainFingerprint, ProfileName: string;
  end;

  TTyProblemsView = class
  private
    FContext: TTyProblemsContext;
    FFilter: TTyProblemsFilter;
    FNodeFiles: array of string;
    FNodeRows: array of Integer;
    FNodeCount: Integer;
    FProjection: TTyProblemsProjection;
    FRowNodes: array of TTyTreeNodeId;
    FRowCount: Integer;
    FSurface: ITyTreeSurface;
    function Units: TStrings;
    function Query: TTyProblemsQuery;
    procedure Note(ANode: TTyTreeNodeId; ARow: Integer; const AFile: string);
    procedure Bind(AProjection: TTyProblemsProjection;
      const AFilter: TTyProblemsFilter; const AContext: TTyProblemsContext);
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    function RowTotal(AProjection: TTyProblemsProjection;
      const AFilter: TTyProblemsFilter;
      const AContext: TTyProblemsContext): Integer;
    procedure Render(AProjection: TTyProblemsProjection;
      const AFilter: TTyProblemsFilter; const AContext: TTyProblemsContext);
    function RowForNode(ANode: TTyTreeNodeId): Integer;
    function NodeForRow(ARow: Integer): TTyTreeNodeId;
    function GroupFileForNode(ANode: TTyTreeNodeId): string;
    property RowCount: Integer read FRowCount;
  end;

implementation

constructor TTyProblemsView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyProblemsView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyProblemsView.Bind(AProjection: TTyProblemsProjection;
  const AFilter: TTyProblemsFilter; const AContext: TTyProblemsContext);
begin
  FProjection := AProjection;
  FFilter := AFilter;
  FContext := AContext;
end;

function TTyProblemsView.Units: TStrings;
begin
  if FFilter.ProjectOnly then
    Result := FContext.ProjectUnits
  else
    Result := nil;
end;

function SeverityIcon(ASeverity: TCompilerDiagnosticSeverity): string;
begin
  case ASeverity of
    cdsError, cdsFatal: Result := 'circle-x';
    cdsWarning: Result := 'triangle-alert';
  else
    Result := 'info';
  end;
end;

procedure TTyProblemsView.Note(ANode: TTyTreeNodeId; ARow: Integer;
  const AFile: string);
begin
  if ANode >= Length(FNodeRows) then
  begin
    SetLength(FNodeRows, ANode * 2 + 16);
    SetLength(FNodeFiles, ANode * 2 + 16);
  end;
  FNodeRows[ANode] := ARow;
  FNodeFiles[ANode] := AFile;
  if ANode >= FNodeCount then
    FNodeCount := ANode + 1;
  if ARow >= 0 then
    FRowNodes[ARow] := ANode;
end;

function TTyProblemsView.Query: TTyProblemsQuery;
begin
  Result := Default(TTyProblemsQuery);
  if FFilter.LifecycleOnly then
    Result.Scope := psLifecycle
  else if FFilter.ProducerOnly then
    Result.Scope := psProducer
  else if FFilter.BuildContextOnly then
    Result.Scope := psFullContext
  else if FFilter.ProjectOnly then
    Result.Scope := psProject
  else
    Result.Scope := psAll;
  Result.Severities := FFilter.Severities;
  Result.ProjectUnits := Units;
  Result.ProjectPath := FContext.ProjectPath;
  Result.ConfigurationName := FContext.ConfigurationName;
  Result.TargetCpu := FContext.TargetCpu;
  Result.TargetOs := FContext.TargetOs;
  Result.WidgetSet := FContext.WidgetSet;
  Result.SubTarget := FContext.SubTarget;
  Result.ToolchainFingerprint := FContext.ToolchainFingerprint;
  Result.ProfileName := FContext.ProfileName;
  Result.Producer := FFilter.ProducerName;
  Result.Lifetime := FFilter.LifecycleName;
end;

function TTyProblemsView.RowTotal(AProjection: TTyProblemsProjection;
  const AFilter: TTyProblemsFilter;
  const AContext: TTyProblemsContext): Integer;
var
  Group: Integer;
  Groups: TTyProblemsGroups;
begin
  Bind(AProjection, AFilter, AContext);
  Result := 0;
  if not Assigned(FProjection) then
    Exit;
  Groups := FProjection.Grouped(Query);
  for Group := 0 to High(Groups) do
  begin
    Inc(Result);
    if not Groups[Group].Collapsed then
      Inc(Result, Length(Groups[Group].Entries));
  end;
end;

procedure TTyProblemsView.Render(AProjection: TTyProblemsProjection;
  const AFilter: TTyProblemsFilter; const AContext: TTyProblemsContext);
var
  Group, Entry, Entries, Row, HeaderRow, EntryRow, Index: Integer;
  FileName, Needle: string;
  Collapsed, AnyShown: Boolean;
  Groups: TTyProblemsGroups;
  Shown: array of Boolean;
  Header, Node: TTyTreeNodeId;
begin
  FRowCount := RowTotal(AProjection, AFilter, AContext);
  SetLength(FRowNodes, FRowCount);
  for Index := 0 to FRowCount - 1 do
    FRowNodes[Index] := TyNoTreeNode;
  FNodeRows := nil;
  FNodeFiles := nil;
  FNodeCount := 0;
  Needle := LowerCase(Trim(FFilter.Text));
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not Assigned(FProjection) then
      Exit;
    Groups := FProjection.Grouped(Query);
    Row := 0;
    for Group := 0 to High(Groups) do
    begin
      FileName := Groups[Group].FileName;
      Collapsed := Groups[Group].Collapsed;
      HeaderRow := Row;
      Inc(Row);
      Entries := Length(Groups[Group].Entries);
      SetLength(Shown, Entries);
      AnyShown := Entries = 0;
      for Entry := 0 to Entries - 1 do
      begin
        Shown[Entry] := (Needle = '') or
          (Pos(Needle, LowerCase(Groups[Group].Entries[Entry].Text)) > 0) or
          (Pos(Needle, LowerCase(FileName)) > 0);
        AnyShown := AnyShown or Shown[Entry];
      end;
      if (Needle <> '') and (Entries = 0) then
        AnyShown := Pos(Needle, LowerCase(FileName)) > 0;
      if not AnyShown then
      begin
        if not Collapsed then
          Inc(Row, Entries);
        Continue;
      end;
      Header := FSurface.AddNode(TyNoTreeNode, Groups[Group].HeaderText,
        'file', not Collapsed);
      Note(Header, HeaderRow, FileName);
      for Entry := 0 to Entries - 1 do
      begin
        EntryRow := -1;
        if not Collapsed then
        begin
          EntryRow := Row;
          Inc(Row);
        end;
        if not Shown[Entry] then
          Continue;
        Node := FSurface.AddNode(Header, Groups[Group].Entries[Entry].Text,
          SeverityIcon(Groups[Group].Entries[Entry].Diagnostic.Severity),
          False);
        Note(Node, EntryRow, '');
      end;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyProblemsView.RowForNode(ANode: TTyTreeNodeId): Integer;
begin
  if (ANode < 0) or (ANode >= FNodeCount) then
    Exit(-1);
  Result := FNodeRows[ANode];
end;

function TTyProblemsView.NodeForRow(ARow: Integer): TTyTreeNodeId;
begin
  if (ARow < 0) or (ARow >= FRowCount) then
    Exit(TyNoTreeNode);
  Result := FRowNodes[ARow];
end;

function TTyProblemsView.GroupFileForNode(ANode: TTyTreeNodeId): string;
begin
  if (ANode < 0) or (ANode >= FNodeCount) then
    Exit('');
  Result := FNodeFiles[ANode];
end;

end.
