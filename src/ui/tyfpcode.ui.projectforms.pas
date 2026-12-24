unit tyfpcode.ui.projectforms;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.Button, tyControls.CheckListBox,
  tyfpcode.app.projectoptions, tyfpcode.design.formunit;

type
  TTyProjectFormsFrame = class(TTyFrame)
    IntroLabel: TTyLabel;
    FormsList: TTyCheckListBox;
    ButtonPanel: TTyPanel;
    MainButton: TTyButton;
    UpButton: TTyButton;
    DownButton: TTyButton;
  private
    FListed: TTyCreatedForms;
    FOptions: TTyProjectOptions;
    FRevision: Integer;
    procedure Fill(const AForms: TTyCreatedForms; ACreated,
      ASelected: Integer);
    procedure HandleCheck(Sender: TObject);
    procedure HandleDownClick(Sender: TObject);
    procedure HandleMainClick(Sender: TObject);
    procedure HandleSelect(Sender: TObject);
    procedure HandleUpClick(Sender: TObject);
    procedure MoveTo(APlace: Integer);
    procedure ShowButtons;
    procedure ShowForms;
    procedure Take;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AOptions: TTyProjectOptions);
    procedure Poll;
    procedure Unbind;
    property Listed: TTyCreatedForms read FListed;
  end;

resourcestring
  ProjectFormMain = '%s  (main form)';

implementation

{$R *.lfm}

uses
  SysUtils;

constructor TTyProjectFormsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FormsList.OnClickCheck := @HandleCheck;
  FormsList.OnClick := @HandleSelect;
  MainButton.OnClick := @HandleMainClick;
  UpButton.OnClick := @HandleUpClick;
  DownButton.OnClick := @HandleDownClick;
end;

procedure TTyProjectFormsFrame.Bind(AOptions: TTyProjectOptions);
begin
  FOptions := AOptions;
  ShowForms;
end;

procedure TTyProjectFormsFrame.Unbind;
begin
  FOptions := nil;
end;

procedure TTyProjectFormsFrame.Poll;
begin
  if Assigned(FOptions) and (FRevision <> FOptions.Revision) then
    ShowForms;
end;

procedure TTyProjectFormsFrame.ShowForms;
begin
  FRevision := FOptions.Revision;
  Fill(Concat(FOptions.Forms, FOptions.OtherForms),
    Length(FOptions.Forms), FormsList.ItemIndex);
end;

procedure TTyProjectFormsFrame.Fill(const AForms: TTyCreatedForms;
  ACreated, ASelected: Integer);
var
  Index: Integer;
begin
  FListed := Copy(AForms);
  FormsList.Items.BeginUpdate;
  try
    FormsList.Items.Clear;
    for Index := 0 to High(FListed) do
    begin
      if (Index = 0) and (ACreated > 0) then
        FormsList.Items.Add(Format(ProjectFormMain, [FListed[Index].Name]))
      else
        FormsList.Items.Add(FListed[Index].Name);
      FormsList.Checked[Index] := Index < ACreated;
    end;
  finally
    FormsList.Items.EndUpdate;
  end;
  if ASelected < FormsList.Items.Count then
    FormsList.ItemIndex := ASelected;
  ShowButtons;
end;

procedure TTyProjectFormsFrame.ShowButtons;
var
  Index: Integer;
begin
  Index := FormsList.ItemIndex;
  MainButton.Enabled := (Index > 0) or
    ((Index = 0) and not FormsList.Checked[0]);
  UpButton.Enabled := (Index > 0) and FormsList.Checked[Index];
  DownButton.Enabled := (Index >= 0) and FormsList.Checked[Index] and
    (Index < High(FListed)) and FormsList.Checked[Index + 1];
end;

procedure TTyProjectFormsFrame.Take;
var
  Index: Integer;
  Created: TTyCreatedForms;
  Kept: string;
begin
  Created := nil;
  Kept := '';
  if FormsList.ItemIndex >= 0 then
    Kept := FListed[FormsList.ItemIndex].Name;
  for Index := 0 to High(FListed) do
    if FormsList.Checked[Index] then
      Created := Concat(Created, [FListed[Index]]);
  FOptions.SetForms(Created);
  ShowForms;
  for Index := 0 to High(FListed) do
    if FListed[Index].Name = Kept then
      FormsList.ItemIndex := Index;
  ShowButtons;
end;

procedure TTyProjectFormsFrame.MoveTo(APlace: Integer);
var
  Created, From: Integer;
  Form: TTyCreatedForm;
  Moved: TTyCreatedForms;
begin
  From := FormsList.ItemIndex;
  Moved := Copy(FListed);
  Form := Moved[From];
  Delete(Moved, From, 1);
  Insert(Form, Moved, APlace);
  Created := Length(FOptions.Forms) + Ord(not FormsList.Checked[From]);
  FOptions.SetForms(Copy(Moved, 0, Created));
  ShowForms;
  FormsList.ItemIndex := APlace;
  ShowButtons;
end;

procedure TTyProjectFormsFrame.HandleCheck(Sender: TObject);
begin
  Take;
end;

procedure TTyProjectFormsFrame.HandleSelect(Sender: TObject);
begin
  ShowButtons;
end;

procedure TTyProjectFormsFrame.HandleMainClick(Sender: TObject);
begin
  MoveTo(0);
end;

procedure TTyProjectFormsFrame.HandleUpClick(Sender: TObject);
begin
  MoveTo(FormsList.ItemIndex - 1);
end;

procedure TTyProjectFormsFrame.HandleDownClick(Sender: TObject);
begin
  MoveTo(FormsList.ItemIndex + 1);
end;

end.
