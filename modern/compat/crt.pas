{ Minimal stand-in for Turbo Pascal's "crt" unit that reads the keyboard
  from the graph window instead of the terminal. }
unit crt;

{$mode objfpc}

interface

function  KeyPressed: Boolean;
function  ReadKey: Char;
procedure Delay(MS: Word);

implementation

uses graph, sysutils;

function KeyPressed: Boolean;
begin
  Result := GraphKeyPressed;
end;

function ReadKey: Char;
begin
  Result := GraphReadKey;
end;

procedure Delay(MS: Word);
begin
  GraphPumpEvents;
  Sleep(MS);
end;

end.
