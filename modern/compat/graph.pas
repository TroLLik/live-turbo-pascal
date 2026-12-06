{ Minimal stand-in for Borland's BGI "graph" unit (640x480, 16 EGA colors),
  drawn in an X11 window, so that old Turbo Pascal programs compile with
  Free Pascal on modern systems.

  It also replaces the DOS mouse driver (int 33h): MouseInit / MouseShow /
  MouseHide / MouseRead do what functions 0 / 1 / 2 / 3 of int 33h did. }
unit graph;

{$mode objfpc}

interface

const
  Detect = 0;
  grOk   = 0;
  grNotDetected = -2;

procedure InitGraph(var GraphDriver, GraphMode: SmallInt; const PathToDriver: string);
function  GraphResult: SmallInt;
procedure CloseGraph;
procedure PutPixel(X, Y: SmallInt; Color: Word);
function  GetMaxX: SmallInt;
function  GetMaxY: SmallInt;

{ int 33h replacements }
procedure MouseInit;
procedure MouseShow;
procedure MouseHide;
procedure MouseRead(var Buttons, X, Y: SmallInt);

{ used by the companion crt unit }
procedure GraphPumpEvents;
function  GraphKeyPressed: Boolean;
function  GraphReadKey: Char;
function  GraphActive: Boolean;

implementation

uses x, xlib, xutil, ctypes, sysutils;

{$linklib X11}

const
  ScreenW = 640;
  ScreenH = 480;
  EGA: array[0..15] of LongWord = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);

var
  Dpy: PDisplay = nil;
  Win: TWindow;
  Back: TPixmap;
  GC: TGC;
  WMDelete: TAtom;
  LastResult: SmallInt = grOk;
  CurColor: LongInt = -1;
  MouseX: SmallInt = 0;
  MouseY: SmallInt = 0;
  MouseBtn: SmallInt = 0;
  KeyBuf: array[0..63] of Char;
  KeyHead: Integer = 0;
  KeyTail: Integer = 0;

procedure PushKey(C: Char);
begin
  if (KeyTail + 1) mod Length(KeyBuf) <> KeyHead then
  begin
    KeyBuf[KeyTail] := C;
    KeyTail := (KeyTail + 1) mod Length(KeyBuf);
  end;
end;

procedure GraphPumpEvents;
var
  Ev: TXEvent;
  Buf: array[0..15] of Char;
  Sym: TKeySym;
  N, I: Integer;
begin
  if Dpy = nil then Exit;
  while XPending(Dpy) > 0 do
  begin
    XNextEvent(Dpy, @Ev);
    case Ev._type of
      Expose:
        XCopyArea(Dpy, Back, Win, GC, 0, 0, ScreenW, ScreenH, 0, 0);
      MotionNotify:
        begin
          MouseX := Ev.xmotion.x;
          MouseY := Ev.xmotion.y;
        end;
      ButtonPress, ButtonRelease:
        begin
          MouseX := Ev.xbutton.x;
          MouseY := Ev.xbutton.y;
          case Ev.xbutton.button of
            1: if Ev._type = ButtonPress then MouseBtn := MouseBtn or 1
                                         else MouseBtn := MouseBtn and not 1;
            3: if Ev._type = ButtonPress then MouseBtn := MouseBtn or 2
                                         else MouseBtn := MouseBtn and not 2;
          end;
        end;
      KeyPress:
        begin
          N := XLookupString(@Ev.xkey, @Buf[0], SizeOf(Buf), @Sym, nil);
          if N = 0 then PushKey(#0)       { arrows, F-keys etc. }
          else for I := 0 to N - 1 do PushKey(Buf[I]);
        end;
      ClientMessage:
        if TAtom(Ev.xclient.data.l[0]) = WMDelete then
        begin
          CloseGraph;
          Halt;
        end;
    end;
  end;
end;

procedure InitGraph(var GraphDriver, GraphMode: SmallInt; const PathToDriver: string);
var
  Scr: cint;
  Hints: PXSizeHints;
begin
  Dpy := XOpenDisplay(nil);
  if Dpy = nil then
  begin
    LastResult := grNotDetected;
    Exit;
  end;
  Scr := DefaultScreen(Dpy);
  Win := XCreateSimpleWindow(Dpy, RootWindow(Dpy, Scr), 0, 0, ScreenW, ScreenH,
                             0, 0, BlackPixel(Dpy, Scr));
  XStoreName(Dpy, Win, PChar(ParamStr(0)));

  Hints := XAllocSizeHints;
  Hints^.flags := PMinSize or PMaxSize;
  Hints^.min_width := ScreenW;  Hints^.max_width := ScreenW;
  Hints^.min_height := ScreenH; Hints^.max_height := ScreenH;
  XSetWMNormalHints(Dpy, Win, Hints);
  XFree(Hints);

  WMDelete := XInternAtom(Dpy, 'WM_DELETE_WINDOW', False);
  XSetWMProtocols(Dpy, Win, @WMDelete, 1);
  XSelectInput(Dpy, Win, ExposureMask or KeyPressMask or ButtonPressMask or
                         ButtonReleaseMask or PointerMotionMask);

  GC := XCreateGC(Dpy, Win, 0, nil);
  Back := XCreatePixmap(Dpy, Win, ScreenW, ScreenH, DefaultDepth(Dpy, Scr));
  XSetForeground(Dpy, GC, 0);
  XFillRectangle(Dpy, Back, GC, 0, 0, ScreenW, ScreenH);
  CurColor := 0;

  XMapRaised(Dpy, Win);
  XFlush(Dpy);
  GraphDriver := 9; { VGA }
  GraphMode := 2;   { VGAHi }
  LastResult := grOk;
end;

function GraphResult: SmallInt;
begin
  Result := LastResult;
  LastResult := grOk;
end;

procedure CloseGraph;
begin
  if Dpy = nil then Exit;
  XFreePixmap(Dpy, Back);
  XFreeGC(Dpy, GC);
  XDestroyWindow(Dpy, Win);
  XCloseDisplay(Dpy);
  Dpy := nil;
end;

procedure PutPixel(X, Y: SmallInt; Color: Word);
begin
  if (Dpy = nil) or (X < 0) or (Y < 0) or (X >= ScreenW) or (Y >= ScreenH) then Exit;
  if CurColor <> (Color and 15) then
  begin
    CurColor := Color and 15;
    XSetForeground(Dpy, GC, EGA[CurColor]);
  end;
  XDrawPoint(Dpy, Back, GC, X, Y);
  XDrawPoint(Dpy, Win, GC, X, Y);
end;

function GetMaxX: SmallInt; begin Result := ScreenW - 1; end;
function GetMaxY: SmallInt; begin Result := ScreenH - 1; end;

procedure MouseInit; begin GraphPumpEvents; end;
procedure MouseShow; begin end;
procedure MouseHide; begin end;

procedure MouseRead(var Buttons, X, Y: SmallInt);
begin
  GraphPumpEvents;
  Buttons := MouseBtn;
  { Like int 33h functions 7/8 (set mouse range): keep the cursor where
    "coord div 5 + 0..3" stays inside a 128x96 field of 5px cells. }
  X := MouseX; if X < 5 then X := 5; if X > 634 then X := 634;
  Y := MouseY; if Y < 5 then Y := 5; if Y > 474 then Y := 474;
end;

function GraphKeyPressed: Boolean;
begin
  GraphPumpEvents;
  Result := KeyHead <> KeyTail;
end;

function GraphReadKey: Char;
begin
  while not GraphKeyPressed do
  begin
    XFlush(Dpy);
    Sleep(10);
  end;
  Result := KeyBuf[KeyHead];
  KeyHead := (KeyHead + 1) mod Length(KeyBuf);
end;

function GraphActive: Boolean;
begin
  Result := Dpy <> nil;
end;

end.
