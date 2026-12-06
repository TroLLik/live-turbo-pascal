Program LIVE;

uses graph,crt;
const color=3;
      N=5;
      sizeX=128;
      sizeY=96;
      born=3;
      deathMax=5;
      deathMin=2;
      del=1;


Var Gd, Gm, k, l: Integer;
    x, y, nation: integer;
    mas         : array [1..sizeX, 1..sizeY] of byte;
    NatCol      : array [1..20] of byte;
    i,j,o       : integer;
    prov        : integer;
    smert_ditya : integer;
    Child_death : integer;
    SetX        : Set of 1..sizeX;
    SetY        : Set of 1..SizeY;
    InSet       : LongInt;
    a,mx,my       : Integer;

Procedure kvadr(var x,y: integer);
Var i,j : integer;
BEgin
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,2;
   int 33h;
 end;
{$ELSE}
 MouseHide;
{$ENDIF}

 for i:=1 to N-1 do
 For j:=1 to N-1 do
     putpixel(x*5+i,y*5+j,Color);

{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,1;
   int 33h;
 end;
{$ELSE}
 MouseShow;
{$ENDIF}

End;

Procedure kvadrCol(var x,y,col: integer);
Var i,j : integer;
BEgin
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,2;
   int 33h;
 end;
{$ELSE}
 MouseHide;
{$ENDIF}
 for i:=1 to N-1 do
 For j:=1 to N-1 do
     putpixel(x*5+i,y*5+j,col);
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,1;
   int 33h;
 end;
{$ELSE}
 MouseShow;
{$ENDIF}
End;


Procedure kvadrCLEAR(var x,y: integer);
Var i,j : integer;
BEgin
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,2;
   int 33h;
 end;
{$ELSE}
 MouseHide;
{$ENDIF}
 for i:=1 to N-1 do
 For j:=1 to N-1 do
     putpixel(x*5+i,y*5+j,2);
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,1;
   int 33h;
 end;
{$ELSE}
 MouseShow;
{$ENDIF}
End;

Procedure kvadrDEAD(var x,y: integer);
Var i,j : integer;
BEgin
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,2;
   int 33h;
 end;
{$ELSE}
 MouseHide;
{$ENDIF}
 for i:=1 to N-1 do
 For j:=1 to N-1 do
     putpixel(x*5+i,y*5+j,8);
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,1;
   int 33h;
 end;
{$ELSE}
 MouseShow;
{$ENDIF}
End;


Procedure zatir(var x,y : integer);
Var i,j : integer;
BEgin
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,2;
   int 33h;
 end;
{$ELSE}
 MouseHide;
{$ENDIF}
 for i:=0 to N-1 do
 For j:=0 to N-1 do
     putpixel(x*5+i,y*5+j,0);
{$IFDEF MSDOS}
 asm             {risjvanie maus}
   mov ax,1;
   int 33h;
 end;
{$ELSE}
 MouseShow;
{$ENDIF}
End;



Begin

 Gd:=Detect;
 InitGraph(Gd, Gm, '');
 If GraphResult <> grOk Then Halt(1);
 randomize;

{$IFDEF MSDOS}
 asm             {inicilizaciia maus}
         mov ax,0;
         int 33h;
          end;
{$ELSE}
 MouseInit;
{$ENDIF}
{$IFDEF MSDOS}
 asm             {risjvanie maus}
         mov ax,1;
         int 33h;
 end;
{$ELSE}
 MouseShow;
{$ENDIF}

 For i:=1 to sizeX do
     For j:=1 to sizeY do
        mas[i,j]:=0;

InSet := 0;
SetX  := [];
SetY  := [];

Repeat

Repeat


{$IFDEF MSDOS}
      asm
        mov ax,3;
        int 33h;
        mov a,bx;    {opredelenie majatia knopki}
        mov mx,cx;    {opredelenie koord. x}
        mov my,dx;    {opredelenie koord. y}
      end;
{$ELSE}
      MouseRead(a,mx,my);
{$ENDIF}

      if a=1 then
         BEGIN {left}

                i:=(random(3)+(mX div 5));
                j:=(random(3)+(mY div 5));
                mas[i,j]:=1;
                kvadrCLEAR(i,j);
                SetX := SetX  + [i];
                SetY := SetY  + [j];
                InSet:= Inset + 1;

         END;

      if a=2 then
         BEGIN {right}

                For i:=1+(mX div 5) to 3+(mX div 5) do
                For j:=1+(my div 5) to 3+(my div 5) do
                begin
                  if mas[i,j] = 1 then
                  begin
                     mas[i,j]:=2;
                     kvadrDEAD(i,j);
                     SetX := SetX  + [i];
                     SetY := SetY  + [j];
                     InSet:= Inset + 1;
                  end;
                end;
         END;
      if a=3 then  {left and right}
      a:=0;

 i:=random(sizeX-1)+1;
 j:=random(sizeY-1)+1;


 if not ((i in SetX) and (j in SetY)) then
 begin

   prov:=0;
   if mas[i,j]=1 then
   Begin

     if mas[i+1,j]=1 then prov:=prov+1;
     if mas[i-1,j]=1 then prov:=prov+1;
     if mas[i,j+1]=1 then prov:=prov+1;
     if mas[i,j-1]=1 then prov:=prov+1;
     if mas[i+1,j+1]=1 then prov:=prov+1;
     if mas[i+1,j-1]=1 then prov:=prov+1;
     if mas[i-1,j+1]=1 then prov:=prov+1;
     if mas[i-1,j-1]=1 then prov:=prov+1;
     if (prov>=deathMax)or(prov<=deathMin) then
        Begin
          mas[i,j]:=2;
          kvadrDEAD(i,j);
          SetX := SetX  + [i];
          SetY := SetY  + [j];
          delay(del);
        End;

   End
   Else
   Begin

     if mas[i+1,j]=1 then prov:=prov+1;
     if mas[i-1,j]=1 then prov:=prov+1;
     if mas[i,j+1]=1 then prov:=prov+1;
     if mas[i,j-1]=1 then prov:=prov+1;
     if mas[i+1,j+1]=1 then prov:=prov+1;
     if mas[i+1,j-1]=1 then prov:=prov+1;
     if mas[i-1,j+1]=1 then prov:=prov+1;
     if mas[i-1,j-1]=1 then prov:=prov+1;

     if (prov>=born) then
     Begin

        mas[i,j]:=3;
        kvadr(i,j);
        SetX := SetX + [i];
        SetY := SetY + [j];
        delay(del);

     End;

   End;

   if keypressed then halt;
   InSet:=InSet+1;

 end;


Until Inset >= sizeX*SizeY;

InSet := 0;
SetX  := [];
SetY  := [];

For i:=1 to 4 do delay(del);

For i:=1 to SizeX do
For j:=1 to Sizey do
  begin
    if mas[i,j]=3 then
    begin
        KvadrCLEAR(i,j);
        mas[i,j]:=1;
    end;
    if mas[i,j]=2 then
    begin
       zatir(i,j);
       mas[i,j]:=0;
    end;
  end;

For i:=1 to 4 do delay(del);

Until keypressed;
 ReadLn;
 CloseGraph;
End.
