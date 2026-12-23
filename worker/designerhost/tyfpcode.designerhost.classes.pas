unit tyfpcode.designerhost.classes;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDesignMethod = class
  private
    FName: string;
  public
    constructor Create(const AName: string);
    property Name: string read FName;
  end;

  TTyDesignMethods = class
  private
    FItems: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    function MethodNamed(const AName: string): TMethod;
    procedure Rename(const AOld, ANew: string);
  end;

function DesignMethodName(const AMethod: TMethod): string;
function DesignedClass(AAncestor: TComponentClass; const AClassName,
  AUnitName: string): TComponentClass;
function IsDesignedClass(AClass: TClass): Boolean;

implementation

uses
  TypInfo;

const
  TypeInfoBytes = 1024;

var
  Designed: TFPList;

constructor TTyDesignMethod.Create(const AName: string);
begin
  inherited Create;
  FName := AName;
end;

constructor TTyDesignMethods.Create;
begin
  inherited Create;
  FItems := TStringList.Create;
  FItems.OwnsObjects := True;
  FItems.CaseSensitive := False;
  FItems.Sorted := True;
end;

destructor TTyDesignMethods.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

function TTyDesignMethods.MethodNamed(const AName: string): TMethod;
var
  Index: Integer;
begin
  Result.Code := nil;
  Result.Data := nil;
  if AName = '' then
    Exit;
  if not FItems.Find(AName, Index) then
    Index := FItems.AddObject(AName, TTyDesignMethod.Create(AName));
  Result.Data := FItems.Objects[Index];
end;

procedure TTyDesignMethods.Rename(const AOld, ANew: string);
var
  Index: Integer;
  Method: TTyDesignMethod;
begin
  if not FItems.Find(AOld, Index) then
    Exit;
  Method := TTyDesignMethod(FItems.Objects[Index]);
  FItems.OwnsObjects := False;
  FItems.Delete(Index);
  FItems.OwnsObjects := True;
  Method.FName := ANew;
  FItems.AddObject(ANew, Method);
end;

function DesignMethodName(const AMethod: TMethod): string;
begin
  Result := '';
  if (AMethod.Code = nil) and (AMethod.Data <> nil) and
    (TObject(AMethod.Data).ClassType = TTyDesignMethod) then
    Result := TTyDesignMethod(AMethod.Data).Name;
end;

function VirtualMethodBytes(AClass: TClass): SizeInt;
var
  Entry: PPointer;
begin
  Entry := PPointer(Pointer(AClass) + vmtMethodStart);
  while Entry^ <> nil do
    Inc(Entry);
  Result := Pointer(Entry) - (Pointer(AClass) + vmtMethodStart) +
    SizeOf(Pointer);
end;

function DesignedClass(AAncestor: TComponentClass; const AClassName,
  AUnitName: string): TComponentClass;
var
  Data: PTypeData;
  Info: PTypeInfo;
  NameText: PShortString;
  ParentCell, ParentInfoCell: PPointer;
  Table: PVmt;
  TailBytes: SizeInt;
begin
  TailBytes := VirtualMethodBytes(AAncestor);
  Table := AllocMem(vmtMethodStart + TailBytes);
  Move(Pointer(AAncestor)^, Table^, vmtMethodStart + TailBytes);
  GetMem(NameText, Length(AClassName) + 1);
  NameText^[0] := Chr(Length(AClassName));
  if AClassName <> '' then
    Move(AClassName[1], NameText^[1], Length(AClassName));
  Table^.vClassName := NameText;
  GetMem(ParentCell, SizeOf(Pointer));
  ParentCell^ := Pointer(AAncestor);
  Table^.vParentRef := Pointer(ParentCell);
  Info := AllocMem(TypeInfoBytes);
  Info^.Kind := tkClass;
  Info^.Name := AClassName;
  Data := GetTypeData(Info);
  Data^.ClassType := TClass(Table);
  GetMem(ParentInfoCell, SizeOf(Pointer));
  ParentInfoCell^ := AAncestor.ClassInfo;
  Data^.ParentInfoRef := Pointer(ParentInfoCell);
  Data^.PropCount := GetTypeData(PTypeInfo(AAncestor.ClassInfo))^.PropCount;
  Data^.UnitName := AUnitName;
  Table^.vTypeInfo := Info;
  Result := TComponentClass(Pointer(Table));
  Designed.Add(Pointer(Result));
end;

function IsDesignedClass(AClass: TClass): Boolean;
begin
  Result := Designed.IndexOf(Pointer(AClass)) >= 0;
end;

initialization
  Designed := TFPList.Create;
finalization
  Designed.Free;
end.
