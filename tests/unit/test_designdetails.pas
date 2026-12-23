unit test_designdetails;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.details;

type
  TDesignDetailsTests = class(TTestCase)
  published
    procedure RowsComeBackWithTheirListsAndFlags;
    procedure ARowKnowsItsPath;
    procedure ARowKnowsItsLook;
    procedure ComponentsComeBack;
    procedure VerbsComeBack;
    procedure AChangeComesBack;
    procedure PlacesComeBack;
    procedure BrokenTextIsRefused;
    procedure NamesAreJoinedAndSplit;
  end;

implementation

procedure TDesignDetailsTests.RowsComeBackWithTheirListsAndFlags;
var
  Back, Given: TTyDesignRows;
  Reason: string;
begin
  Given := Default(TTyDesignRows);
  Given.Components := 'Button1';
  Given.ClassText := 'TButton';
  SetLength(Given.Lists, 1);
  Given.Lists[0] := ['alNone', 'alTop'];
  SetLength(Given.Rows, 2);
  Given.Rows[0].Name := 'Align';
  Given.Rows[0].Value := 'alTop';
  Given.Rows[0].Kind := drkList;
  Given.Rows[0].Flags := [drfModified, drfListOnly];
  Given.Rows[0].List := 0;
  Given.Rows[0].TypeText := 'TAlign';
  Given.Rows[1].Name := 'OnClick';
  Given.Rows[1].Kind := drkEvent;
  Given.Rows[1].List := -1;
  Given.Rows[1].Signature := 'procedure(Sender: TObject)';
  AssertTrue(DecodeDesignRows(EncodeDesignRows(Given), Back, Reason));
  AssertEquals('of the component', 'Button1', Back.Components);
  AssertEquals('of its class', 'TButton', Back.ClassText);
  AssertEquals('two rows', 2, Length(Back.Rows));
  AssertEquals('the value', 'alTop', Back.Rows[0].Value);
  AssertTrue('the kind', Back.Rows[0].Kind = drkList);
  AssertTrue('the flags', Back.Rows[0].Flags = [drfModified, drfListOnly]);
  AssertEquals('the list', 'alTop', Back.Lists[Back.Rows[0].List][1]);
  AssertEquals('the type', 'TAlign', Back.Rows[0].TypeText);
  AssertTrue('the event', Back.Rows[1].Kind = drkEvent);
  AssertEquals('has no list', -1, Back.Rows[1].List);
  AssertEquals('and a signature', 'procedure(Sender: TObject)',
    Back.Rows[1].Signature);
end;

procedure TDesignDetailsTests.ARowKnowsItsPath;
var
  Rows: TTyDesignRows;

  procedure Add(const AName: string; ADepth: Integer);
  begin
    SetLength(Rows.Rows, Length(Rows.Rows) + 1);
    Rows.Rows[High(Rows.Rows)].Name := AName;
    Rows.Rows[High(Rows.Rows)].Depth := ADepth;
  end;

begin
  Rows := Default(TTyDesignRows);
  Add('Align', 0);
  Add('Font', 0);
  Add('Size', 1);
  Add('Style', 1);
  Add('fsBold', 2);
  Add('Width', 0);
  AssertEquals('a row of its own', 'Align', DesignRowPath(Rows, 0));
  AssertEquals('one level down', 'Font.Size', DesignRowPath(Rows, 2));
  AssertEquals('two levels down', 'Font.Style.fsBold',
    DesignRowPath(Rows, 4));
  AssertEquals('and up again', 'Width', DesignRowPath(Rows, 5));
end;

procedure TDesignDetailsTests.ComponentsComeBack;
var
  Back, Given: TTyDesignComponents;
  Reason: string;
begin
  Given := Default(TTyDesignComponents);
  Given.IconFile := 'C:\icons.bgra';
  Given.IconSize := 24;
  Given.IconCount := 1;
  Given.Problems := ['SQLDBLaz: no library'];
  SetLength(Given.Items, 1);
  Given.Items[0].ClassText := 'TButton';
  Given.Items[0].Page := 'Standard';
  Given.Items[0].UnitText := 'StdCtrls';
  Given.Items[0].PackageText := 'LCLBase';
  Given.Items[0].IsControl := True;
  Given.Items[0].Icon := 0;
  AssertTrue(DecodeDesignComponents(EncodeDesignComponents(Given), Back,
    Reason));
  AssertEquals('the class', 'TButton', Back.Items[0].ClassText);
  AssertEquals('its page', 'Standard', Back.Items[0].Page);
  AssertEquals('its unit', 'StdCtrls', Back.Items[0].UnitText);
  AssertEquals('its package', 'LCLBase', Back.Items[0].PackageText);
  AssertTrue('that it is a control', Back.Items[0].IsControl);
  AssertEquals('its icon', 0, Back.Items[0].Icon);
  AssertEquals('the icons', 'C:\icons.bgra', Back.IconFile);
  AssertEquals('their size', 24, Back.IconSize);
  AssertEquals('what went wrong', 'SQLDBLaz: no library', Back.Problems[0]);
end;

procedure TDesignDetailsTests.VerbsComeBack;
var
  Back, Given: TTyDesignVerbs;
  Reason: string;
begin
  SetLength(Given, 2);
  Given[0].Caption := 'Edit &Items...';
  Given[0].Enabled := True;
  Given[1].Caption := 'Delete Page';
  Given[1].Checked := True;
  Given[1].Depth := 1;
  Given[1].Action := '0/3';
  AssertTrue(DecodeDesignVerbs(EncodeDesignVerbs(Given), Back, Reason));
  AssertEquals('two', 2, Length(Back));
  AssertEquals('by caption', 'Edit &Items...', Back[0].Caption);
  AssertTrue('one can be chosen', Back[0].Enabled and
    not Back[1].Enabled);
  AssertTrue('one is checked', Back[1].Checked);
  AssertEquals('one is inside the other', 1, Back[1].Depth);
  AssertEquals('and knows how it is run', '0/3', Back[1].Action);
end;

procedure TDesignDetailsTests.AChangeComesBack;
var
  Back, Given: TTyDesignChange;
  Reason: string;
begin
  Given := Default(TTyDesignChange);
  Given.Changed := True;
  Given.Lfm := 'object Form1: TForm1'#13#10'end'#13#10;
  Given.LabelText := 'Create Button1';
  Given.Selection := ['Button1', 'Edit1'];
  Given.Scene := '{"root":{"name":"Form1"}}';
  Given.ShowMethod := 'Button1Click';
  SetLength(Given.Methods, 1);
  Given.Methods[0].Name := 'Button1Click';
  Given.Methods[0].Signature := 'procedure(Sender: TObject)';
  Given.Methods[0].Units := ['Classes', 'Controls'];
  SetLength(Given.Renames, 1);
  Given.Renames[0].FromName := 'A';
  Given.Renames[0].ToName := 'B';
  Given.Units := ['DB'];
  AssertTrue(DecodeDesignChange(EncodeDesignChange(Given), Back, Reason));
  AssertTrue('that it changed', Back.Changed);
  AssertEquals('the text', Given.Lfm, Back.Lfm);
  AssertEquals('its name', 'Create Button1', Back.LabelText);
  AssertEquals('the selection', 'Edit1', Back.Selection[1]);
  AssertEquals('the scene', Given.Scene, Back.Scene);
  AssertEquals('the method to show', 'Button1Click', Back.ShowMethod);
  AssertEquals('the method to make', 'procedure(Sender: TObject)',
    Back.Methods[0].Signature);
  AssertEquals('with its units', 'Controls', Back.Methods[0].Units[1]);
  AssertEquals('the method to rename', 'B', Back.Renames[0].ToName);
  AssertEquals('the units', 'DB', Back.Units[0]);
end;

procedure TDesignDetailsTests.PlacesComeBack;
var
  Back, Given: TTyDesignPlaces;
  Reason: string;
begin
  SetLength(Given, 1);
  Given[0].Name := 'Button1';
  Given[0].Left := -8;
  Given[0].Top := 16;
  Given[0].Width := 75;
  Given[0].Height := 25;
  AssertTrue(DecodeDesignPlaces(EncodeDesignPlaces(Given), Back, Reason));
  AssertEquals('one place', '-8,16,75,25', Format('%d,%d,%d,%d',
    [Back[0].Left, Back[0].Top, Back[0].Width, Back[0].Height]));
  AssertEquals('by name', 'Button1', Back[0].Name);
end;

procedure TDesignDetailsTests.BrokenTextIsRefused;
var
  Change: TTyDesignChange;
  Components: TTyDesignComponents;
  Places: TTyDesignPlaces;
  Reason: string;
  Rows: TTyDesignRows;
  Verbs: TTyDesignVerbs;
begin
  AssertFalse(DecodeDesignRows('no', Rows, Reason));
  AssertTrue('with a reason', Reason <> '');
  AssertFalse(DecodeDesignComponents('[]', Components, Reason));
  AssertFalse(DecodeDesignVerbs('{', Verbs, Reason));
  AssertFalse(DecodeDesignChange('', Change, Reason));
  AssertFalse(DecodeDesignPlaces('7', Places, Reason));
end;

procedure TDesignDetailsTests.ARowKnowsItsLook;
var
  Rows: TTyDesignRows;

  procedure Add(const AName: string; ADepth: Integer;
    AKind: TTyDesignRowKind; AFlags: TTyDesignRowFlags;
    ALook: TTyDesignRowLook);
  var
    Place: Integer;
  begin
    Place := Length(Rows.Rows);
    SetLength(Rows.Rows, Place + 1);
    Rows.Rows[Place].Name := AName;
    Rows.Rows[Place].Depth := ADepth;
    Rows.Rows[Place].Kind := AKind;
    Rows.Rows[Place].Flags := AFlags;
    AssertEquals(AName, Ord(ALook), Ord(DesignRowLook(Rows, Place)));
  end;

begin
  Rows := Default(TTyDesignRows);
  Add('Action', 0, drkList, [drfReference, drfMore], drlReference);
  Add('Caption of the action', 1, drkText, [], drlPart);
  Add('Another reference in it', 1, drkList, [drfReference], drlReference);
  Add('Anchors', 0, drkSet, [drfReadOnly, drfMore], drlPlain);
  Add('akTop', 1, drkBoolean, [], drlPlain);
  Add('Caption', 0, drkText, [drfModified], drlPlain);
  Add('Font', 0, drkClass, [drfReadOnly, drfMore], drlPlain);
  Add('Size', 1, drkText, [], drlPart);
  Add('Style', 1, drkSet, [drfReadOnly, drfMore], drlPart);
  Add('fsBold', 2, drkBoolean, [], drlPart);
  Add('Version', 0, drkText, [drfReadOnly], drlFixed);
  Add('Items', 0, drkText, [drfReadOnly, drfDialog], drlPlain);
  Add('OnClick', 0, drkEvent, [], drlPlain);
end;

procedure TDesignDetailsTests.NamesAreJoinedAndSplit;
begin
  AssertEquals('two', 'A,B', JoinNames(['A', 'B']));
  AssertEquals('none', '', JoinNames(nil));
  AssertEquals('two again', 2, Length(SplitNames('A,B')));
  AssertEquals('none again', 0, Length(SplitNames('')));
end;

initialization
  RegisterTest(TDesignDetailsTests);
end.
