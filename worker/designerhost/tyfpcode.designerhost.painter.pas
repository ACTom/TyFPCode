unit tyfpcode.designerhost.painter;

{$mode objfpc}{$H+}

interface

uses
  Windows, SysUtils, Controls, Graphics;

procedure PaintDesignTo(ARoot: TWinControl; ACanvas: TCanvas);

implementation

uses
  Types, CommCtrl, Themes, UxTheme, TmSchema, LMessages, LCLMessageGlue, Win32Proc;

const
  ThemedBorderWidth = 2;

function OwnerOf(AWindow: HWND): TWinControl;
begin
  Result := GetWin32WindowInfo(AWindow)^.WinControl;
  if Assigned(Result) and not (Result.HandleAllocated and
    (Result.Handle = AWindow)) then
    Result := nil;
end;

function ShowsItsParent(AWindow: HWND; AControl: TWinControl): Boolean;
begin
  if csOpaque in AControl.ControlStyle then
    Exit(False);
  Result := GetWin32WindowInfo(AWindow)^.NeedParentPaint or
    (ThemeServices.ThemesEnabled and
    (csParentBackground in AControl.ControlStyle));
end;

procedure PaintOverItsParent(AWindow: HWND; AControl: TWinControl;
  ATarget: HDC);
var
  Offset: TRect;
  Painting: TPaintStruct;
  Request: TLMPaint;
  Saved: Integer;
begin
  Saved := SaveDC(ATarget);
  ThemeServices.DrawParentBackground(AWindow, ATarget, nil, False);
  RestoreDC(ATarget, Saved);
  Painting := Default(TPaintStruct);
  Painting.hdc := ATarget;
  Windows.GetClientRect(AWindow, Painting.rcPaint);
  Request := Default(TLMPaint);
  Request.Msg := LM_PAINT;
  Request.DC := ATarget;
  Request.PaintStruct := @Painting;
  GetLCLClientBoundsOffset(AControl, Offset);
  Saved := SaveDC(ATarget);
  OffsetWindowOrgEx(ATarget, -Offset.Left, -Offset.Top, nil);
  DeliverMessage(AControl, Request);
  RestoreDC(ATarget, Saved);
end;

procedure FinishProgress(AWindow: HWND);
var
  Place, Top: LRESULT;
begin
  Place := SendMessage(AWindow, PBM_GETPOS, 0, 0);
  Top := SendMessage(AWindow, PBM_GETRANGE, 0, 0);
  if Place = Top then
    SendMessage(AWindow, PBM_SETRANGE32, SendMessage(AWindow, PBM_GETRANGE,
      1, 0), Top + 1);
  SendMessage(AWindow, PBM_SETPOS, Place + 1, 0);
  SendMessage(AWindow, PBM_SETPOS, Place, 0);
  if Place = Top then
    SendMessage(AWindow, PBM_SETRANGE32, SendMessage(AWindow, PBM_GETRANGE,
      1, 0), Top);
end;

procedure PaintClient(AWindow: HWND; ATarget: HDC);
var
  Control: TWinControl;
begin
  if SameText(WndClassName(AWindow), PROGRESS_CLASS) then
    FinishProgress(AWindow);
  Control := OwnerOf(AWindow);
  if Assigned(Control) and ShowsItsParent(AWindow, Control) then
    PaintOverItsParent(AWindow, Control, ATarget)
  else if Assigned(Control) then
    SendMessage(AWindow, WM_PRINT, WPARAM(ATarget), PRF_CLIENT)
  else
    SendMessage(AWindow, WM_PRINT, WPARAM(ATarget), PRF_CLIENT or
      PRF_ERASEBKGND);
end;

procedure DrawSystemBorder(AWindow: HWND; ATarget: HDC;
  const APlace: TRect);
var
  Theme: HTHEME;
begin
  Theme := 0;
  if SameText(WndClassName(AWindow), 'Edit') or
    (Pos('LISTBOX', UpperCase(WndClassName(AWindow))) > 0) then
    Theme := OpenThemeData(AWindow, 'edit');
  if Theme = 0 then
  begin
    ThemeServices.DrawElement(ATarget, ThemeServices.GetElementDetails(
      teEditTextNormal), APlace);
    Exit;
  end;
  DrawThemeBackground(Theme, ATarget, EP_EDITBORDER_NOSCROLL, EPSN_NORMAL,
    APlace, nil);
  CloseThemeData(Theme);
end;

procedure PaintBorder(AWindow: HWND; ATarget: HDC; AWidth, AHeight: Integer);
var
  Saved: Integer;
begin
  SendMessage(AWindow, WM_PRINT, WPARAM(ATarget), PRF_NONCLIENT);
  if not ThemeServices.ThemesEnabled or (GetWindowLong(AWindow,
    GWL_EXSTYLE) and WS_EX_CLIENTEDGE = 0) then
    Exit;
  Saved := SaveDC(ATarget);
  ExcludeClipRect(ATarget, ThemedBorderWidth, ThemedBorderWidth,
    AWidth - ThemedBorderWidth, AHeight - ThemedBorderWidth);
  DrawSystemBorder(AWindow, ATarget, Types.Rect(0, 0, AWidth, AHeight));
  RestoreDC(ATarget, Saved);
end;

procedure PaintWindow(AWindow: HWND; ATarget: HDC; ALeft, ATop: Integer;
  AWithBorder: Boolean);
var
  Child: HWND;
  Client, Place: TRect;
  Corner: Windows.TPoint;
  Saved: Integer;
begin
  Windows.GetWindowRect(AWindow, Place);
  Windows.GetClientRect(AWindow, Client);
  Corner := Default(Windows.TPoint);
  Windows.ClientToScreen(AWindow, Corner);
  Saved := SaveDC(ATarget);
  try
    if AWithBorder then
    begin
      SetViewportOrgEx(ATarget, ALeft, ATop, nil);
      IntersectClipRect(ATarget, 0, 0, Place.Right - Place.Left,
        Place.Bottom - Place.Top);
      if (Client.Right <> Place.Right - Place.Left) or
        (Client.Bottom <> Place.Bottom - Place.Top) then
        PaintBorder(AWindow, ATarget, Place.Right - Place.Left,
          Place.Bottom - Place.Top);
      Inc(ALeft, Corner.X - Place.Left);
      Inc(ATop, Corner.Y - Place.Top);
    end;
    SetViewportOrgEx(ATarget, ALeft, ATop, nil);
    IntersectClipRect(ATarget, 0, 0, Client.Right, Client.Bottom);
    PaintClient(AWindow, ATarget);
    Child := GetWindow(AWindow, GW_CHILD);
    if Child <> 0 then
      Child := GetWindow(Child, GW_HWNDLAST);
    while Child <> 0 do
    begin
      if GetWindowLong(Child, GWL_STYLE) and WS_VISIBLE <> 0 then
      begin
        Windows.GetWindowRect(Child, Place);
        PaintWindow(Child, ATarget, ALeft + Place.Left - Corner.X,
          ATop + Place.Top - Corner.Y, True);
      end;
      Child := GetWindow(Child, GW_HWNDPREV);
    end;
  finally
    RestoreDC(ATarget, Saved);
  end;
end;

procedure PaintDesignTo(ARoot: TWinControl; ACanvas: TCanvas);
begin
  ACanvas.Changing;
  PaintWindow(ARoot.Handle, ACanvas.Handle, 0, 0, False);
  ACanvas.Changed;
end;

end.
