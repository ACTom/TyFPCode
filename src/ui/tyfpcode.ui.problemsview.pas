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
    function GroupCount: Integer;
    function GroupFile(AGroup: Integer): string;
    function EntryCount(AGroup: Integer): Integer;
    function HeaderText(AGroup: Integer): string;
    function RowText(AGroup, AEntry: Integer): string;
    function TryEntry(AGroup, AEntry: Integer;
      out ADiagnostic: TCompilerDiagnostic): Boolean;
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

function TTyProblemsView.GroupCount: Integer;
begin
  with FContext do
    if FFilter.LifecycleOnly then
      Result := FProjection.GroupCountInLifecycle(FFilter.Severities, Units,
        ProjectPath, ConfigurationName, TargetCpu, TargetOs, WidgetSet,
        SubTarget, ToolchainFingerprint, ProfileName, FFilter.ProducerName,
        FFilter.LifecycleName)
    else if FFilter.ProducerOnly then
      Result := FProjection.GroupCountInProducer(FFilter.Severities, Units,
        ProjectPath, ConfigurationName, TargetCpu, TargetOs, WidgetSet,
        SubTarget, ToolchainFingerprint, ProfileName, FFilter.ProducerName)
    else if FFilter.BuildContextOnly then
      Result := FProjection.GroupCountInFullContext(FFilter.Severities, Units,
        ProjectPath, ConfigurationName, TargetCpu, TargetOs, WidgetSet,
        SubTarget, ToolchainFingerprint, ProfileName)
    else if FFilter.ProjectOnly then
      Result := FProjection.GroupCountInProject(FFilter.Severities, Units)
    else
      Result := FProjection.GroupCount(FFilter.Severities);
end;

function TTyProblemsView.GroupFile(AGroup: Integer): string;
begin
  with FContext do
    if FFilter.LifecycleOnly then
      Result := FProjection.GroupFileNameInLifecycle(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName, FFilter.LifecycleName)
    else if FFilter.ProducerOnly then
      Result := FProjection.GroupFileNameInProducer(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName)
    else if FFilter.BuildContextOnly then
      Result := FProjection.GroupFileNameInFullContext(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName)
    else if FFilter.ProjectOnly then
      Result := FProjection.GroupFileNameInProject(AGroup,
        FFilter.Severities, Units)
    else
      Result := FProjection.GroupFileName(AGroup, FFilter.Severities);
end;

function TTyProblemsView.EntryCount(AGroup: Integer): Integer;
begin
  with FContext do
    if FFilter.LifecycleOnly then
      Result := FProjection.GroupEntryCountInLifecycle(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName, FFilter.LifecycleName)
    else if FFilter.ProducerOnly then
      Result := FProjection.GroupEntryCountInProducer(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName)
    else if FFilter.BuildContextOnly then
      Result := FProjection.GroupEntryCountInFullContext(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName)
    else if FFilter.ProjectOnly then
      Result := FProjection.GroupEntryCountInProject(AGroup,
        FFilter.Severities, Units)
    else
      Result := FProjection.GroupEntryCount(AGroup, FFilter.Severities);
end;

function TTyProblemsView.HeaderText(AGroup: Integer): string;
begin
  with FContext do
    if FFilter.LifecycleOnly then
      Result := FProjection.GroupHeaderTextInLifecycle(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName, FFilter.LifecycleName)
    else if FFilter.ProducerOnly then
      Result := FProjection.GroupHeaderTextInProducer(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName)
    else if FFilter.BuildContextOnly then
      Result := FProjection.GroupHeaderTextInFullContext(AGroup,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName)
    else if FFilter.ProjectOnly then
      Result := FProjection.GroupHeaderTextInProject(AGroup,
        FFilter.Severities, Units)
    else
      Result := FProjection.GroupHeaderText(AGroup, FFilter.Severities);
end;

function TTyProblemsView.RowText(AGroup, AEntry: Integer): string;
begin
  with FContext do
    if FFilter.LifecycleOnly then
      Result := FProjection.GroupedRowTextInLifecycle(AGroup, AEntry,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName, FFilter.LifecycleName)
    else if FFilter.ProducerOnly then
      Result := FProjection.GroupedRowTextInProducer(AGroup, AEntry,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName)
    else if FFilter.BuildContextOnly then
      Result := FProjection.GroupedRowTextInFullContext(AGroup, AEntry,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName)
    else if FFilter.ProjectOnly then
      Result := FProjection.GroupedRowTextInProject(AGroup, AEntry,
        FFilter.Severities, Units)
    else
      Result := FProjection.GroupedRowText(AGroup, AEntry, FFilter.Severities);
end;

function TTyProblemsView.TryEntry(AGroup, AEntry: Integer;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
var
  OutputRow: Integer;
begin
  with FContext do
    if FFilter.LifecycleOnly then
      Result := FProjection.GroupedEntryInLifecycle(AGroup, AEntry,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName, FFilter.LifecycleName, ADiagnostic, OutputRow)
    else if FFilter.ProducerOnly then
      Result := FProjection.GroupedEntryInProducer(AGroup, AEntry,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        FFilter.ProducerName, ADiagnostic, OutputRow)
    else if FFilter.BuildContextOnly then
      Result := FProjection.GroupedEntryInFullContext(AGroup, AEntry,
        FFilter.Severities, Units, ProjectPath, ConfigurationName, TargetCpu,
        TargetOs, WidgetSet, SubTarget, ToolchainFingerprint, ProfileName,
        ADiagnostic, OutputRow)
    else if FFilter.ProjectOnly then
      Result := FProjection.GroupedEntryInProject(AGroup, AEntry,
        FFilter.Severities, Units, ADiagnostic, OutputRow)
    else
      Result := FProjection.GroupedEntry(AGroup, AEntry, FFilter.Severities,
        ADiagnostic, OutputRow);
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

function TTyProblemsView.RowTotal(AProjection: TTyProblemsProjection;
  const AFilter: TTyProblemsFilter;
  const AContext: TTyProblemsContext): Integer;
var
  Group: Integer;
begin
  Bind(AProjection, AFilter, AContext);
  Result := 0;
  if not Assigned(FProjection) then
    Exit;
  for Group := 0 to GroupCount - 1 do
  begin
    Inc(Result);
    if not FProjection.IsGroupCollapsed(GroupFile(Group)) then
      Inc(Result, EntryCount(Group));
  end;
end;

procedure TTyProblemsView.Render(AProjection: TTyProblemsProjection;
  const AFilter: TTyProblemsFilter; const AContext: TTyProblemsContext);
var
  Group, Entry, Entries, Row, HeaderRow, EntryRow, Index: Integer;
  FileName, Needle: string;
  Collapsed, AnyShown: Boolean;
  Texts: array of string;
  Shown: array of Boolean;
  Header, Node: TTyTreeNodeId;
  Diagnostic: TCompilerDiagnostic;
  Icon: string;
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
    Row := 0;
    for Group := 0 to GroupCount - 1 do
    begin
      FileName := GroupFile(Group);
      Collapsed := FProjection.IsGroupCollapsed(FileName);
      HeaderRow := Row;
      Inc(Row);
      Entries := EntryCount(Group);
      SetLength(Texts, Entries);
      SetLength(Shown, Entries);
      AnyShown := Entries = 0;
      for Entry := 0 to Entries - 1 do
      begin
        Texts[Entry] := RowText(Group, Entry);
        Shown[Entry] := (Needle = '') or
          (Pos(Needle, LowerCase(Texts[Entry])) > 0) or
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
      Header := FSurface.AddNode(TyNoTreeNode, HeaderText(Group), 'file',
        not Collapsed);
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
        Icon := 'info';
        if TryEntry(Group, Entry, Diagnostic) then
          Icon := SeverityIcon(Diagnostic.Severity);
        Node := FSurface.AddNode(Header, Texts[Entry], Icon, False);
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
