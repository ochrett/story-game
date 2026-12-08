unit uCalcLogic;

{ RUANG 10 companion - calculator logic.
  Pure functions only (no LCL dependency) so every solver can be tested
  without the user interface. Each solver takes the raw text of the input
  fields and returns a multi-line result text. It never raises an exception
  for bad user input: it returns False and a helpful message instead. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math;

type
  TFieldKind = (fkEdit, fkCombo);

  TToolField = record
    Caption: string;    // label text shown to the left of the field
    UnitText: string;   // unit shown to the right of an edit field
    Example: string;    // grey placeholder hint inside the edit field
    Kind: TFieldKind;
    Items: string;      // combo items separated by '|'
  end;

  TSolveFunc = function(const V: array of string; out Res: string): Boolean;

  TToolDef = record
    Id: string;
    Name: string;
    UsedIn: string;
    Formula: string;
    Fields: array of TToolField;
    Solve: TSolveFunc;
  end;

function ToolCount: Integer;
function GetTool(Index: Integer): TToolDef;

{ Exposed so the number rules can be reused and tested. }
function TryParseNumber(const S: string; out X: Double): Boolean;
function Fmt(X: Double; Dp: Integer): string;
function FmtTrim(X: Double; Dp: Integer): string;

implementation

const
  MaxMagnitude = 1.0E15;
  DigitChars = '0123456789ABCDEF';

var
  Tools: array of TToolDef;

{ ------------------------------------------------------------------ }
{ Formatting and parsing helpers                                      }
{ ------------------------------------------------------------------ }

function Fmt(X: Double; Dp: Integer): string;
var
  FS: TFormatSettings;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  if Abs(X) < 0.5 * Power(10.0, -Dp) then
    X := 0;  // avoid printing "-0.00"
  Result := FloatToStrF(X, ffFixed, 18, Dp, FS);
end;

function FmtTrim(X: Double; Dp: Integer): string;
begin
  Result := Fmt(X, Dp);
  if Pos('.', Result) > 0 then
  begin
    while (Length(Result) > 0) and (Result[Length(Result)] = '0') do
      Delete(Result, Length(Result), 1);
    if (Length(Result) > 0) and (Result[Length(Result)] = '.') then
      Delete(Result, Length(Result), 1);
  end;
  if Result = '' then
    Result := '0';
end;

function TryParseNumber(const S: string; out X: Double): Boolean;
var
  T: string;
  I: Integer;
  FS: TFormatSettings;
begin
  Result := False;
  X := 0;
  T := Trim(S);
  if T = '' then
    Exit;
  T := StringReplace(T, ',', '.', [rfReplaceAll]);  // accept "," as decimal point
  for I := 1 to Length(T) do
    if not (T[I] in ['0'..'9', '.', '+', '-', 'e', 'E']) then
      Exit;
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  FS.ThousandSeparator := #0;
  if not TryStrToFloat(T, X, FS) then
  begin
    X := 0;
    Exit;
  end;
  if IsNan(X) or IsInfinite(X) then
  begin
    X := 0;
    Exit;
  end;
  Result := True;
end;

{ Required number. Err is filled when the field is empty, not a number or huge. }
function GetNum(const S, Name: string; out X: Double; out Err: string): Boolean;
begin
  Result := False;
  X := 0;
  Err := '';
  if Trim(S) = '' then
  begin
    Err := 'Input needed: please enter a value for "' + Name + '".';
    Exit;
  end;
  if not TryParseNumber(S, X) then
  begin
    X := 0;
    Err := '"' + Name + '" must be a number (digits with "." or "," as the ' +
      'decimal point). You typed: "' + Trim(S) + '".';
    Exit;
  end;
  if Abs(X) > MaxMagnitude then
  begin
    X := 0;
    Err := '"' + Name + '" is too large. Please use a value below 1 000 000 000 000 000.';
    Exit;
  end;
  Result := True;
end;

{ Optional number: an empty field is fine (Has = False). }
function GetOpt(const S, Name: string; out Has: Boolean; out X: Double;
  out Err: string): Boolean;
begin
  Err := '';
  X := 0;
  Has := Trim(S) <> '';
  if not Has then
  begin
    Result := True;
    Exit;
  end;
  Result := GetNum(S, Name, X, Err);
end;

procedure AddLine(var Res: string; const S: string);
begin
  Res := Res + S + LineEnding;
end;

function Clamp01(X: Double): Double;
begin
  if X < -1 then
    Result := -1
  else if X > 1 then
    Result := 1
  else
    Result := X;
end;

{ ------------------------------------------------------------------ }
{ C1 - Battery runtime and discharge-rate optimizer                   }
{ ------------------------------------------------------------------ }

function BatteryVerdict(Rmin, P: Double; HasT: Boolean; Treq: Double;
  HasPm: Boolean; Pmin: Double): string;
begin
  if HasT and (Rmin < Treq) then
    Result := 'Too short'
  else if HasPm and (P < Pmin) then
    Result := 'Performance too low'
  else if HasT or HasPm then
    Result := 'Feasible'
  else
    Result := 'No exam limits entered';
end;

function SolveC1(const V: array of string; out Res: string): Boolean;
var
  E, A, B, P, Treq, Pmin, D, Rh, Rm, dRh, dRm: Double;
  HasT, HasPm: Boolean;
  Err: string;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Usable battery energy E', E, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Fixed draw a', A, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'Performance coefficient b', B, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[3], 'Performance fraction p', P, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[4], 'Required exam runtime', HasT, Treq, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[5], 'Minimum usable performance', HasPm, Pmin, Err) then begin Res := Err; Exit; end;

  if (E <= 0) or (A <= 0) or (B <= 0) then
  begin
    Res := 'Enter values greater than zero for E, a and b.';
    Exit;
  end;
  if (P < 0) or (P > 1) then
  begin
    Res := 'The performance fraction p must be between 0 and 1 (for example 0.55 for 55 %).';
    Exit;
  end;
  if HasT and (Treq <= 0) then
  begin
    Res := 'The required exam runtime must be greater than zero minutes.';
    Exit;
  end;
  if HasPm and ((Pmin < 0) or (Pmin > 1)) then
  begin
    Res := 'The minimum usable performance must be between 0 and 1.';
    Exit;
  end;

  D := A + B * P * P;
  Rh := E / D;
  Rm := 60 * Rh;
  dRh := -2 * B * E * P / (D * D);
  dRm := 60 * dRh;

  AddLine(Res, 'Working: D = a + b·p² = ' + FmtTrim(A, 2) + ' + ' + FmtTrim(B, 2) +
    ' × ' + FmtTrim(P, 2) + '² = ' + Fmt(D, 1) + ' W');
  AddLine(Res, '');
  AddLine(Res, 'Power draw      D(p)  = ' + Fmt(D, 1) + ' W');
  AddLine(Res, 'Runtime         R     = ' + Fmt(Rm, 0) + ' min  (' + Fmt(Rh, 2) + ' h)');
  AddLine(Res, 'Rate of change  dR/dp = ' + Fmt(dRm, 0) + ' min per unit of performance');
  AddLine(Res, '                      (about ' + Fmt(dRm * 0.1, 0) + ' min for every +0.10 of p)');
  AddLine(Res, '');
  AddLine(Res, 'dR/dp < 0 means every extra percent of performance costs runtime, ' +
    'and the cost grows as p grows.');
  if HasT or HasPm then
  begin
    AddLine(Res, '');
    if HasT then
    begin
      AddLine(Res, 'Runtime margin    R - T_req = ' + Fmt(Rm - Treq, 0) + ' min');
      if Rm >= Treq then
        AddLine(Res, 'Runtime check     Enough for the exam')
      else
        AddLine(Res, 'Runtime check     Too short');
    end;
    if HasPm then
    begin
      if P >= Pmin then
        AddLine(Res, 'Performance check p is at or above the minimum')
      else
        AddLine(Res, 'Performance check Performance too low');
    end;
    AddLine(Res, 'Verdict           ' + BatteryVerdict(Rm, P, HasT, Treq, HasPm, Pmin));
  end;
  Result := True;
end;

function SolveC1Compare(const V: array of string; out Res: string): Boolean;
var
  E, A, B, Treq, Pmin, D, Rm: Double;
  HasT, HasPm, AnyRow: Boolean;
  Ps: array[0..3] of Double;
  HasP: array[0..3] of Boolean;
  Err: string;
  I: Integer;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Usable battery energy E', E, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Fixed draw a', A, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'Performance coefficient b', B, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[3], 'Required exam runtime', HasT, Treq, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[4], 'Minimum usable performance', HasPm, Pmin, Err) then begin Res := Err; Exit; end;
  if (E <= 0) or (A <= 0) or (B <= 0) then
  begin
    Res := 'Enter values greater than zero for E, a and b.';
    Exit;
  end;
  if HasT and (Treq <= 0) then
  begin
    Res := 'The required exam runtime must be greater than zero minutes.';
    Exit;
  end;
  if HasPm and ((Pmin < 0) or (Pmin > 1)) then
  begin
    Res := 'The minimum usable performance must be between 0 and 1.';
    Exit;
  end;
  AnyRow := False;
  for I := 0 to 3 do
  begin
    if not GetOpt(V[5 + I], 'Performance p (row ' + IntToStr(I + 1) + ')',
      HasP[I], Ps[I], Err) then
    begin
      Res := Err;
      Exit;
    end;
    if HasP[I] then
    begin
      if (Ps[I] < 0) or (Ps[I] > 1) then
      begin
        Res := 'Row ' + IntToStr(I + 1) + ': p must be between 0 and 1.';
        Exit;
      end;
      AnyRow := True;
    end;
  end;
  if not AnyRow then
  begin
    Res := 'Input needed: type at least one performance value p (between 0 and 1) in a row.';
    Exit;
  end;

  AddLine(Res, 'Row   p      D (W)    R (min)   Verdict');
  AddLine(Res, '---   ----   ------   -------   --------------------');
  for I := 0 to 3 do
    if HasP[I] then
    begin
      D := A + B * Ps[I] * Ps[I];
      Rm := 60 * E / D;
      AddLine(Res, IntToStr(I + 1) + '     ' + Fmt(Ps[I], 2) + '   ' + Fmt(D, 1) +
        '     ' + Fmt(Rm, 0) + '       ' +
        BatteryVerdict(Rm, Ps[I], HasT, Treq, HasPm, Pmin));
    end;
  AddLine(Res, '');
  AddLine(Res, 'Each row is judged on its own. The helper does not pick a winner for you.');
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C2 - Percentage loss over time                                      }
{ ------------------------------------------------------------------ }

function SolveC2(const V: array of string; out Res: string): Boolean;
var
  Loss, Interval, Total, Start, Intervals, TotalLoss, Remaining: Double;
  HasStart: Boolean;
  Err: string;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Loss per interval', Loss, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Interval length', Interval, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'Total time', Total, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[3], 'Start charge', HasStart, Start, Err) then begin Res := Err; Exit; end;
  if Loss < 0 then
  begin
    Res := 'The loss per interval cannot be negative.';
    Exit;
  end;
  if Interval <= 0 then
  begin
    Res := 'The interval length must be greater than zero minutes.';
    Exit;
  end;
  if Total < 0 then
  begin
    Res := 'The total time cannot be negative.';
    Exit;
  end;
  if HasStart and ((Start < 0) or (Start > 100)) then
  begin
    Res := 'The start charge must be between 0 % and 100 %.';
    Exit;
  end;

  Intervals := Total / Interval;
  TotalLoss := Loss * Intervals;
  AddLine(Res, 'Working: total loss = loss × (total / interval) = ' + FmtTrim(Loss, 2) +
    ' × (' + FmtTrim(Total, 2) + ' / ' + FmtTrim(Interval, 2) + ')');
  AddLine(Res, '');
  AddLine(Res, 'Number of intervals = ' + Fmt(Intervals, 2));
  if TotalLoss > 100 then
    AddLine(Res, 'Total loss          = 100.0 %  (charge exhausted)')
  else
    AddLine(Res, 'Total loss          = ' + Fmt(TotalLoss, 1) + ' %');
  if HasStart then
  begin
    Remaining := Start - TotalLoss;
    if Remaining <= 0 then
      AddLine(Res, 'Remaining charge    = 0.0 %  (charge exhausted)')
    else
      AddLine(Res, 'Remaining charge    = ' + Fmt(Remaining, 1) + ' %');
  end;
  if Total < Interval then
  begin
    AddLine(Res, '');
    AddLine(Res, 'Note: The total is shorter than one interval.');
  end;
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C3 - Storage capacity check                                         }
{ ------------------------------------------------------------------ }

function SolveC3(const V: array of string; out Res: string): Boolean;
var
  Cap, Used, Req, Free: Double;
  HasReq: Boolean;
  Err: string;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Capacity', Cap, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Used space', Used, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[2], 'Required free space', HasReq, Req, Err) then begin Res := Err; Exit; end;
  if Cap <= 0 then
  begin
    Res := 'The capacity must be greater than zero GB.';
    Exit;
  end;
  if Used < 0 then
  begin
    Res := 'Used space cannot be negative.';
    Exit;
  end;
  if Used > Cap then
  begin
    Res := 'Warning: the used space (' + FmtTrim(Used, 2) + ' GB) is larger than the ' +
      'capacity (' + FmtTrim(Cap, 2) + ' GB). Check the numbers.';
    Exit;
  end;
  if HasReq and (Req < 0) then
  begin
    Res := 'The required free space cannot be negative.';
    Exit;
  end;

  Free := Cap - Used;
  AddLine(Res, 'Working: free = capacity - used = ' + FmtTrim(Cap, 2) + ' - ' +
    FmtTrim(Used, 2));
  AddLine(Res, '');
  AddLine(Res, 'Free space  = ' + Fmt(Free, 1) + ' GB');
  AddLine(Res, 'Used        = ' + Fmt(Used / Cap * 100, 1) + ' % of the capacity');
  if HasReq then
  begin
    if Free >= Req then
      AddLine(Res, 'Fits?       Yes: ' + Fmt(Free, 1) + ' GB free is at least ' +
        Fmt(Req, 1) + ' GB required')
    else
      AddLine(Res, 'Fits?       No: ' + Fmt(Free, 1) + ' GB free is less than ' +
        Fmt(Req, 1) + ' GB required');
  end;
  AddLine(Res, '');
  AddLine(Res, 'Units are decimal GB (1 GB = 1000 MB), the same as the game labels.');
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C4 - Triangle route solver (Law of Cosines + Law of Sines)          }
{ ------------------------------------------------------------------ }

function SolveC4(const V: array of string; out Res: string): Boolean;
var
  ModeB: Boolean;
  AB, AC, BC, AngA, AngB, AngC, SinB, CosA, BC2: Double;
  Err: string;
begin
  Result := False;
  Res := '';
  ModeB := Copy(V[0], 1, 1) = 'B';
  if not GetNum(V[1], 'Side AB', AB, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'Side AC', AC, Err) then begin Res := Err; Exit; end;
  if (AB <= 0) or (AC <= 0) then
  begin
    Res := 'Side lengths must be greater than zero.';
    Exit;
  end;

  if ModeB then
  begin
    if not GetNum(V[4], 'Side BC', BC, Err) then begin Res := Err; Exit; end;
    if BC <= 0 then
    begin
      Res := 'Side lengths must be greater than zero.';
      Exit;
    end;
    if (AB + AC <= BC) or (AB + BC <= AC) or (AC + BC <= AB) then
    begin
      Res := 'These sides cannot form a triangle: each side must be shorter than the ' +
        'sum of the other two.';
      Exit;
    end;
    CosA := Clamp01((AB * AB + AC * AC - BC * BC) / (2 * AB * AC));
    AngA := RadToDeg(ArcCos(CosA));
    AddLine(Res, 'Working (Law of Cosines, solved for A):');
    AddLine(Res, '  cos A = (AB² + AC² - BC²) / (2·AB·AC) = ' + Fmt(CosA, 4));
  end
  else
  begin
    if not GetNum(V[3], 'Included angle A', AngA, Err) then begin Res := Err; Exit; end;
    if (AngA <= 0) or (AngA >= 180) then
    begin
      Res := 'The included angle A must be greater than 0° and less than 180°.';
      Exit;
    end;
    BC2 := AB * AB + AC * AC - 2 * AB * AC * Cos(DegToRad(AngA));
    if BC2 <= 1E-12 then
    begin
      Res := 'These values give a flat (degenerate) triangle. Use a larger angle or different sides.';
      Exit;
    end;
    BC := Sqrt(BC2);
    AddLine(Res, 'Working (Law of Cosines):');
    AddLine(Res, '  BC² = ' + FmtTrim(AB, 2) + '² + ' + FmtTrim(AC, 2) + '² - 2·' +
      FmtTrim(AB, 2) + '·' + FmtTrim(AC, 2) + '·cos ' + FmtTrim(AngA, 1) + '° = ' +
      Fmt(BC2, 2));
    AddLine(Res, '  BC  = ' + Fmt(BC, 2) + ' m');
  end;

  { Law of Sines: sin(B)/AC = sin(A)/BC. asin returns an acute angle, so the
    obtuse case is chosen when AC is the longest side and AC² > AB² + BC². }
  SinB := Clamp01(AC * Sin(DegToRad(AngA)) / BC);
  AngB := RadToDeg(ArcSin(SinB));
  if AC * AC > AB * AB + BC * BC then
    AngB := 180 - AngB;
  AngC := 180 - AngA - AngB;
  AddLine(Res, 'Working (Law of Sines):');
  AddLine(Res, '  sin B = AC·sin A / BC = ' + Fmt(SinB, 4));
  AddLine(Res, '');
  AddLine(Res, 'Side BC      = ' + Fmt(BC, 2) + ' m');
  AddLine(Res, 'Angle A      = ' + Fmt(AngA, 1) + '°');
  AddLine(Res, 'Angle B      = ' + Fmt(AngB, 1) + '°');
  AddLine(Res, 'Angle C      = ' + Fmt(AngC, 1) + '°');
  AddLine(Res, 'Perimeter    = ' + Fmt(AB + BC + AC, 2) + ' m');
  AddLine(Res, '');
  AddLine(Res, 'Two legs AB + AC = ' + Fmt(AB + AC, 2) + ' m   versus   direct BC = ' +
    Fmt(BC, 2) + ' m');
  AddLine(Res, 'The direct line is shorter by ' + Fmt(AB + AC - BC, 2) + ' m');
  AddLine(Res, '');
  AddLine(Res, 'Which rule? Two sides plus the angle BETWEEN them is the Law of Cosines ' +
    'case. The Law of Sines needs one complete angle-and-opposite-side pair.');
  if AngA >= 90 then
    AddLine(Res, 'Note: A is 90° or more, so B and C are acute and there is only one solution.');
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C5 - 3D slant, floor and Manhattan distance                         }
{ ------------------------------------------------------------------ }

function SolveC5(const V: array of string; out Res: string): Boolean;
var
  Dx, Dy, Dz, Slant, Floor2, Manh: Double;
  Err: string;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'dx (floor plan, east-west)', Dx, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'dy (height difference)', Dy, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'dz (floor plan, north-south)', Dz, Err) then begin Res := Err; Exit; end;
  if (Dx = 0) and (Dy = 0) and (Dz = 0) then
  begin
    Res := 'Warning: all three differences are zero, so the two points are in the same place.';
    Exit;
  end;
  Slant := Sqrt(Dx * Dx + Dy * Dy + Dz * Dz);
  Floor2 := Sqrt(Dx * Dx + Dz * Dz);
  Manh := Abs(Dx) + Abs(Dy) + Abs(Dz);
  AddLine(Res, 'Working: slant = √(dx² + dy² + dz²)');
  AddLine(Res, '');
  AddLine(Res, 'Slant (straight 3D line) = ' + Fmt(Slant, 2) + ' m');
  AddLine(Res, 'Floor distance           = ' + Fmt(Floor2, 2) + ' m');
  AddLine(Res, 'Manhattan distance       = ' + Fmt(Manh, 2) + ' m');
  AddLine(Res, 'Manhattan - slant        = ' + Fmt(Manh - Slant, 2) + ' m');
  AddLine(Res, '');
  AddLine(Res, 'A beam travels through air as a straight 3D line, not as a walk along the floor.');
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C6 - Hydraulic press (Pascal's Law)                                 }
{ ------------------------------------------------------------------ }

function SolveC6(const V: array of string; out Res: string): Boolean;
var
  D1, D2, F1, S1, A1, A2, Ratio, P, F2, S2, FT, F2T: Double;
  HasS: Boolean;
  Err: string;
  K: Integer;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Narrow plunger diameter d1', D1, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Wide plunger diameter d2', D2, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'Push force F1', F1, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[3], 'Narrow stroke s1', HasS, S1, Err) then begin Res := Err; Exit; end;
  if (D1 <= 0) or (D2 <= 0) then
  begin
    Res := 'Both diameters must be greater than zero (so the area A1 is not zero).';
    Exit;
  end;
  if F1 <= 0 then
  begin
    Res := 'The push force F1 must be greater than zero newtons.';
    Exit;
  end;
  if HasS and (S1 < 0) then
  begin
    Res := 'The stroke s1 cannot be negative.';
    Exit;
  end;

  A1 := Pi * Sqr(D1 / 2);
  A2 := Pi * Sqr(D2 / 2);
  Ratio := A2 / A1;
  P := F1 / A1;
  F2 := F1 * Ratio;   // unrounded ratio is used on purpose

  AddLine(Res, 'Working: A = π(d/2)²,  P = F1 / A1,  F2 = P × A2');
  AddLine(Res, '');
  AddLine(Res, 'A1 = ' + Fmt(A1, 6) + ' m²   (' + Fmt(A1 * 10000, 2) + ' cm²)');
  AddLine(Res, 'A2 = ' + Fmt(A2, 6) + ' m²   (' + Fmt(A2 * 10000, 2) + ' cm²)');
  AddLine(Res, 'Area ratio A2/A1 = ' + Fmt(Ratio, 2));
  AddLine(Res, 'Pressure P = ' + Fmt(P, 0) + ' Pa   (' + Fmt(P / 1000, 2) + ' kPa)');
  if F2 >= 1000 then
    AddLine(Res, 'Output force F2 = ' + Fmt(F2, 0) + ' N   (' + Fmt(F2 / 1000, 2) + ' kN)')
  else
    AddLine(Res, 'Output force F2 = ' + Fmt(F2, 0) + ' N');
  if HasS then
  begin
    S2 := S1 * A1 / A2;
    AddLine(Res, 'Wide plunger stroke s2 = ' + Fmt(S2, 3) + ' m  (volume is conserved)');
  end;
  AddLine(Res, '');
  AddLine(Res, 'Pressure is transmitted undiminished: F1/A1 = F2/A2. A wider piston gets ' +
    'more force because it has more area.');
  if D2 < D1 then
    AddLine(Res, 'Note: This is a force reducer, not a lift (d2 is smaller than d1).');
  AddLine(Res, '');
  AddLine(Res, 'Force table for these diameters:');
  AddLine(Res, '  F1 (N)    F2 (N)');
  K := 1;
  while K <= 8 do
  begin
    FT := 5 * K;
    F2T := FT * Ratio;
    AddLine(Res, '  ' + Fmt(FT, 0) + '        ' + Fmt(F2T, 0));
    Inc(K);
  end;
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C7 - GLB / GLBB braking distance                                    }
{ ------------------------------------------------------------------ }

function SolveC7(const V: array of string; out Res: string): Boolean;
var
  V0, A, SRoute, Tr, Sb, Tb, LastSec, STotal, T, Vt, St, Cue: Double;
  HasRoute, HasTr: Boolean;
  Err: string;
  I, N: Integer;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Cruise speed v0', V0, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Braking deceleration a', A, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[2], 'Route length', HasRoute, SRoute, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[3], 'Reaction time', HasTr, Tr, Err) then begin Res := Err; Exit; end;
  if V0 < 0 then
  begin
    Res := 'The cruise speed v0 cannot be negative.';
    Exit;
  end;
  if A <= 0 then
  begin
    Res := 'The braking deceleration must be greater than zero (enter its size, e.g. 2.5).';
    Exit;
  end;
  if HasRoute and (SRoute <= 0) then
  begin
    Res := 'The route length must be greater than zero metres.';
    Exit;
  end;
  if HasTr and (Tr < 0) then
  begin
    Res := 'The reaction time cannot be negative.';
    Exit;
  end;
  if not HasTr then
    Tr := 0;
  if V0 = 0 then
  begin
    Res := 'Already stopped: v0 = 0 m/s, so there is no braking distance.';
    Result := True;
    Exit;
  end;

  Sb := V0 * V0 / (2 * A);
  Tb := V0 / A;
  if Tb >= 1 then
    LastSec := Sb - (V0 * (Tb - 1) - 0.5 * A * Sqr(Tb - 1))
  else
    LastSec := Sb;
  STotal := V0 * Tr + Sb;

  AddLine(Res, 'Before braking: GLB - speed is constant at ' + Fmt(V0, 2) + ' m/s.');
  AddLine(Res, 'After braking : GLBB - speed falls linearly, v = v0 - a·t.');
  AddLine(Res, '');
  AddLine(Res, 'Working: s = v0² / (2a) = ' + FmtTrim(V0, 2) + '² / (2 × ' + FmtTrim(A, 2) + ')');
  AddLine(Res, 'Stopping distance   = ' + Fmt(Sb, 2) + ' m');
  AddLine(Res, 'Braking time        = ' + Fmt(Tb, 2) + ' s');
  AddLine(Res, 'Last second covers  = ' + Fmt(LastSec, 2) + ' m');
  if HasTr and (Tr > 0) then
    AddLine(Res, 'With reaction time  = ' + Fmt(STotal, 2) + ' m in total');
  if HasRoute then
  begin
    Cue := SRoute - STotal;
    AddLine(Res, '');
    if Cue < 0 then
      AddLine(Res, 'The route (' + Fmt(SRoute, 2) + ' m) is shorter than the stopping ' +
        'distance, so the bicycle cannot stop on the line at this speed.')
    else
      AddLine(Res, 'Press Brake when ' + Fmt(STotal, 2) + ' m remain, i.e. after ' +
        Fmt(Cue, 2) + ' m of travel.');
  end;
  AddLine(Res, '');
  AddLine(Res, 'Braking table:');
  AddLine(Res, '  t (s)    v (m/s)   s (m)');
  N := Trunc(Tb / 0.5);
  if N > 40 then
    N := 40;
  for I := 0 to N do
  begin
    T := 0.5 * I;
    Vt := V0 - A * T;
    St := V0 * T - 0.5 * A * T * T;
    AddLine(Res, '  ' + Fmt(T, 1) + '      ' + Fmt(Vt, 2) + '      ' + Fmt(St, 2));
  end;
  if (N < 40) and (0.5 * N < Tb - 1E-9) then
    AddLine(Res, '  ' + Fmt(Tb, 2) + '     0.00      ' + Fmt(Sb, 2));
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C8 - Belt speed and position graph                                  }
{ ------------------------------------------------------------------ }

procedure BeltAt(V0, A, Ta, T: Double; out Vt, St: Double);
begin
  if T <= Ta then
  begin
    Vt := V0 + A * T;
    St := V0 * T + 0.5 * A * T * T;
  end
  else
  begin
    Vt := V0 + A * Ta;
    St := V0 * Ta + 0.5 * A * Ta * Ta + (V0 + A * Ta) * (T - Ta);
  end;
end;

function SolveC8(const V: array of string; out Res: string): Boolean;
var
  V0, A, Ta, T, L, Vmax, SAccel, Vt, St, Tcross, Tend, Disc, Vg, Sg: Double;
  HasT, HasL: Boolean;
  Err: string;
  I: Integer;
  Branch: string;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Start speed v0', V0, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[1], 'Acceleration a', A, Err) then begin Res := Err; Exit; end;
  if not GetNum(V[2], 'Acceleration time t_accel', Ta, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[3], 'Query time t', HasT, T, Err) then begin Res := Err; Exit; end;
  if not GetOpt(V[4], 'Belt length L', HasL, L, Err) then begin Res := Err; Exit; end;
  if V0 < 0 then
  begin
    Res := 'The start speed v0 cannot be negative.';
    Exit;
  end;
  if A < 0 then
  begin
    Res := 'The acceleration a cannot be negative for this belt model.';
    Exit;
  end;
  if Ta <= 0 then
  begin
    Res := 'The acceleration time t_accel must be greater than zero seconds.';
    Exit;
  end;
  if HasT and (T < 0) then
  begin
    Res := 'The query time t cannot be negative.';
    Exit;
  end;
  if HasL and (L <= 0) then
  begin
    Res := 'The belt length L must be greater than zero metres.';
    Exit;
  end;
  if not (HasT or HasL) then
  begin
    Res := 'Input needed: enter a query time t, a belt length L, or both.';
    Exit;
  end;
  Vmax := V0 + A * Ta;
  if Vmax <= 0 then
  begin
    Res := 'The belt never moves (v0 and a are both zero). Enter a positive speed or acceleration.';
    Exit;
  end;
  SAccel := V0 * Ta + 0.5 * A * Ta * Ta;

  AddLine(Res, 'Accelerating phase (0 to ' + FmtTrim(Ta, 2) + ' s): v = v0 + a·t');
  AddLine(Res, 'Cruise phase (after ' + FmtTrim(Ta, 2) + ' s): constant v = ' + Fmt(Vmax, 2) + ' m/s');
  AddLine(Res, 'Distance covered while accelerating = ' + Fmt(SAccel, 2) + ' m');
  AddLine(Res, '');
  Tend := 2 * Ta;
  if HasT then
  begin
    BeltAt(V0, A, Ta, T, Vt, St);
    AddLine(Res, 'At t = ' + FmtTrim(T, 2) + ' s:  v(t) = ' + Fmt(Vt, 2) + ' m/s,  s(t) = ' +
      Fmt(St, 2) + ' m');
    if T > Tend then
      Tend := T;
  end;
  if HasL then
  begin
    if L <= SAccel then
    begin
      Branch := 'solved in the accelerating branch (quadratic)';
      if A = 0 then
        Tcross := L / V0
      else
      begin
        Disc := V0 * V0 + 2 * A * L;
        Tcross := (-V0 + Sqrt(Disc)) / A;
      end;
    end
    else
    begin
      Branch := 'solved in the cruise branch';
      Tcross := Ta + (L - SAccel) / Vmax;
    end;
    AddLine(Res, 'The belt length L = ' + FmtTrim(L, 2) + ' m is crossed at t = ' +
      Fmt(Tcross, 2) + ' s  (' + Branch + ')');
    if Tcross > Tend then
      Tend := Tcross;
  end;
  AddLine(Res, '');
  AddLine(Res, 'Speed graph (each # is about ' + Fmt(Vmax / 30, 2) + ' m/s):');
  for I := 0 to 12 do
  begin
    BeltAt(V0, A, Ta, Tend * I / 12, Vg, Sg);
    AddLine(Res, '  t=' + Fmt(Tend * I / 12, 1) + 's  v=' + Fmt(Vg, 2) + '  ' +
      StringOfChar('#', Round(Vg / Vmax * 30)));
  end;
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C9 - Quadratic solver and the rectangle model                       }
{ ------------------------------------------------------------------ }

function SolveC9(const V: array of string; out Res: string): Boolean;
var
  A, B, C, Disc, X1, X2, Area, Diff, Longer, Shorter, VertX, VertY: Double;
  Err: string;
begin
  Result := False;
  Res := '';
  if Copy(V[0], 1, 4) = 'Coef' then
  begin
    if not GetNum(V[1], 'Coefficient a', A, Err) then begin Res := Err; Exit; end;
    if not GetNum(V[2], 'Coefficient b', B, Err) then begin Res := Err; Exit; end;
    if not GetNum(V[3], 'Coefficient c', C, Err) then begin Res := Err; Exit; end;
    if A = 0 then
    begin
      Res := 'Not a quadratic; this is a linear equation (a must not be zero).';
      Exit;
    end;
    Disc := B * B - 4 * A * C;
    AddLine(Res, 'Equation: ' + FmtTrim(A, 2) + 'x² + ' + FmtTrim(B, 2) + 'x + ' +
      FmtTrim(C, 2) + ' = 0');
    AddLine(Res, 'Working: discriminant = b² - 4ac = ' + Fmt(Disc, 2));
    AddLine(Res, '');
    if Disc < -1E-12 then
    begin
      AddLine(Res, 'No real roots (the discriminant is negative).');
    end
    else if Abs(Disc) <= 1E-12 then
    begin
      AddLine(Res, 'One repeated root: x = ' + FmtTrim(-B / (2 * A), 2));
    end
    else
    begin
      X1 := (-B + Sqrt(Disc)) / (2 * A);
      X2 := (-B - Sqrt(Disc)) / (2 * A);
      AddLine(Res, 'x1 = (-b + √disc) / 2a = ' + FmtTrim(X1, 2));
      AddLine(Res, 'x2 = (-b - √disc) / 2a = ' + FmtTrim(X2, 2));
      if X1 >= X2 then
        AddLine(Res, 'Ordered pair (larger first): (' + FmtTrim(X1, 2) + ', ' + FmtTrim(X2, 2) + ')')
      else
        AddLine(Res, 'Ordered pair (larger first): (' + FmtTrim(X2, 2) + ', ' + FmtTrim(X1, 2) + ')');
    end;
    VertX := -B / (2 * A);
    VertY := C - B * B / (4 * A);
    AddLine(Res, '');
    AddLine(Res, 'Vertex = (' + Fmt(VertX, 2) + ', ' + Fmt(VertY, 2) + ')');
  end
  else
  begin
    if not GetNum(V[4], 'Area A', Area, Err) then begin Res := Err; Exit; end;
    if not GetNum(V[5], 'Length minus width d', Diff, Err) then begin Res := Err; Exit; end;
    if Area <= 0 then
    begin
      Res := 'The area must be greater than zero. A side cannot be negative or zero.';
      Exit;
    end;
    if Diff < 0 then
    begin
      Res := 'Enter "length minus width" as zero or a positive number (length is the longer side).';
      Exit;
    end;
    { x(x - d) = A  ->  x² - d·x - A = 0, with a = 1, b = -d, c = -A }
    Disc := Diff * Diff + 4 * Area;
    Longer := (Diff + Sqrt(Disc)) / 2;
    Shorter := Longer - Diff;
    X2 := (Diff - Sqrt(Disc)) / 2;
    AddLine(Res, 'Model: x·(x - d) = A  gives  x² - ' + FmtTrim(Diff, 2) + 'x - ' +
      FmtTrim(Area, 2) + ' = 0');
    AddLine(Res, 'Working: discriminant = ' + Fmt(Disc, 2));
    AddLine(Res, '');
    AddLine(Res, 'Roots: x1 = ' + FmtTrim(Longer, 2) + ',  x2 = ' + FmtTrim(X2, 2));
    if X2 <= 0 then
      AddLine(Res, 'The root ' + FmtTrim(X2, 2) + ' is rejected: A side cannot be negative or zero.');
    AddLine(Res, '');
    AddLine(Res, 'Side lengths, longest first: (' + FmtTrim(Longer, 2) + ', ' +
      FmtTrim(Shorter, 2) + ')');
    AddLine(Res, 'Check: ' + FmtTrim(Longer, 2) + ' × ' + FmtTrim(Shorter, 2) + ' = ' +
      FmtTrim(Longer * Shorter, 2));
  end;
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C10 - Base converter and binary arithmetic                          }
{ ------------------------------------------------------------------ }

function BaseOfItem(const S: string): Integer;
var
  P: Integer;
begin
  P := Pos(' ', S);
  if P = 0 then
    P := Length(S) + 1;
  Result := StrToIntDef(Copy(S, 1, P - 1), 0);
end;

function BaseName(Base: Integer): string;
begin
  case Base of
    2: Result := 'binary (allowed digits: 0 and 1)';
    10: Result := 'decimal (allowed digits: 0 to 9)';
    16: Result := 'hexadecimal (allowed digits: 0 to 9 and A to F)';
  else
    Result := 'base ' + IntToStr(Base);
  end;
end;

function ParseInBase(const Text: string; Base: Integer; const Name: string;
  out N: Int64; out Err: string): Boolean;
var
  T: string;
  I, Dv: Integer;
  Ch: Char;
  Shown: string;
begin
  Result := False;
  N := 0;
  Err := '';
  if (Base <> 2) and (Base <> 10) and (Base <> 16) then
  begin
    Err := 'Please choose a base of 2, 10 or 16.';
    Exit;
  end;
  T := UpperCase(Trim(Text));
  if T = '' then
  begin
    Err := 'Input needed: please enter a value for "' + Name + '".';
    Exit;
  end;
  if T[1] = '-' then
  begin
    Err := 'Negative values are out of scope: the game never shows one. Enter a value of 0 or more.';
    Exit;
  end;
  for I := 1 to Length(T) do
  begin
    Ch := T[I];
    Dv := Pos(Ch, DigitChars) - 1;
    if (Dv < 0) or (Dv >= Base) then
    begin
      if Ch in [#33..#126] then
        Shown := '"' + Ch + '"'
      else
        Shown := 'a non-digit character';
      Err := '"' + Name + '": ' + Shown + ' is not a valid ' + BaseName(Base) + '.';
      if Ch = 'X' then
        Err := Err + ' Type the digits only, without a 0x prefix.';
      Exit;
    end;
    if N > (High(Int64) - Dv) div Base then
    begin
      Err := '"' + Name + '" is too large to convert (the limit is 63 binary digits).';
      N := 0;
      Exit;
    end;
    N := N * Base + Dv;
  end;
  Result := True;
end;

function ToBaseStr(N: Int64; Base: Integer; WithLadder: Boolean;
  var LadderText: string): string;
var
  Q, R: Int64;
  S, Extra: string;
begin
  if N = 0 then
  begin
    Result := '0';
    if WithLadder then
      LadderText := '0 / ' + IntToStr(Base) + ' = 0 r 0' + LineEnding;
    Exit;
  end;
  S := '';
  while N > 0 do
  begin
    Q := N div Base;
    R := N mod Base;
    if WithLadder then
    begin
      Extra := '';
      if R > 9 then
        Extra := '(' + DigitChars[Integer(R) + 1] + ')';
      LadderText := LadderText + IntToStr(N) + ' / ' + IntToStr(Base) + ' = ' +
        IntToStr(Q) + ' r ' + IntToStr(R) + Extra + LineEnding;
    end;
    S := DigitChars[Integer(R) + 1] + S;
    N := Q;
  end;
  Result := S;
end;

function SolveC10Convert(const V: array of string; out Res: string): Boolean;
var
  FromB, ToB: Integer;
  N: Int64;
  Err, Ladder, Conv, Bin: string;
  ShowLadder: Boolean;
begin
  Result := False;
  Res := '';
  FromB := BaseOfItem(V[1]);
  ToB := BaseOfItem(V[2]);
  ShowLadder := Copy(V[3], 1, 1) = 'Y';
  if not ParseInBase(V[0], FromB, 'Value', N, Err) then
  begin
    Res := Err;
    Exit;
  end;
  Ladder := '';
  Conv := ToBaseStr(N, ToB, ShowLadder, Ladder);
  Bin := ToBaseStr(N, 2, False, Ladder);
  AddLine(Res, 'Input        : ' + UpperCase(Trim(V[0])) + '  (base ' + IntToStr(FromB) + ')');
  AddLine(Res, 'Result       : ' + Conv + '  (base ' + IntToStr(ToB) + ')');
  AddLine(Res, 'Decimal value: ' + IntToStr(N));
  AddLine(Res, 'Bit length   : ' + IntToStr(Length(Bin)) + ' bits  (binary ' + Bin + ')');
  if ShowLadder then
  begin
    AddLine(Res, '');
    if ToB = 10 then
      AddLine(Res, 'Division ladder: not needed when the target is decimal.')
    else
    begin
      AddLine(Res, 'Division ladder (decimal ' + IntToStr(N) + ' to base ' + IntToStr(ToB) +
        '), read the remainders from bottom to top:');
      Res := Res + Ladder;
    end;
  end;
  Result := True;
end;

function PadLeftTo(const S: string; W: Integer): string;
begin
  if Length(S) >= W then
    Result := S
  else
    Result := StringOfChar(' ', W - Length(S)) + S;
end;

function SolveC10Arith(const V: array of string; out Res: string): Boolean;
var
  NA, NB, NR: Int64;
  Err, SA, SB, SR, Dummy, Op: string;
  W: Integer;
begin
  Result := False;
  Res := '';
  if not ParseInBase(V[0], 2, 'Operand A', NA, Err) then begin Res := Err; Exit; end;
  if not ParseInBase(V[2], 2, 'Operand B', NB, Err) then begin Res := Err; Exit; end;
  Dummy := '';
  if Copy(V[1], 1, 1) = '+' then
  begin
    Op := '+';
    if NA > High(Int64) - NB then
    begin
      Res := 'The sum is too large to calculate. Use shorter operands.';
      Exit;
    end;
    NR := NA + NB;
  end
  else
  begin
    Op := '-';
    if NB > NA then
    begin
      Res := 'The result would be negative, which is out of scope. Make operand A at least as large as operand B.';
      Exit;
    end;
    NR := NA - NB;
  end;
  SA := ToBaseStr(NA, 2, False, Dummy);
  SB := ToBaseStr(NB, 2, False, Dummy);
  SR := ToBaseStr(NR, 2, False, Dummy);
  W := Length(SA);
  if Length(SB) > W then W := Length(SB);
  if Length(SR) > W then W := Length(SR);
  AddLine(Res, '   ' + PadLeftTo(SA, W));
  AddLine(Res, Op + '  ' + PadLeftTo(SB, W));
  AddLine(Res, '   ' + StringOfChar('-', W));
  AddLine(Res, '   ' + PadLeftTo(SR, W));
  AddLine(Res, '');
  AddLine(Res, 'Binary result : ' + SR);
  AddLine(Res, 'Decimal check : ' + IntToStr(NA) + ' ' + Op + ' ' + IntToStr(NB) + ' = ' +
    IntToStr(NR));
  AddLine(Res, 'Bit length    : ' + IntToStr(Length(SR)) + ' bits');
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ C11 - Element and compound reference (lookup only)                  }
{ ------------------------------------------------------------------ }

type
  TElem = record
    Sym, Name: string;
    Z: Integer;
    Conf: string;
    Val: Integer;
    Grp, Per, Radius, Ionization, Electronegativity: string;
    Note: string;
  end;

  TComp = record
    Formula, Name, Bond, Product, ElA, ElB, Note: string;
  end;

const
  Elements: array[0..11] of TElem = (
    (Sym: 'H'; Name: 'Hydrogen'; Z: 1; Conf: '1 (1s1)'; Val: 1; Grp: '1 (IA)'; Per: '1';
      Radius: '53 pm'; Ionization: '1312 kJ/mol'; Electronegativity: '2.20';
      Note: 'One valence electron; shares 1 pair in covalent bonds (H2O, CH4).'),
    (Sym: 'Li'; Name: 'Lithium'; Z: 3; Conf: '2, 1 (1s2 2s1)'; Val: 1; Grp: '1 (IA)'; Per: '2';
      Radius: '167 pm'; Ionization: '520 kJ/mol'; Electronegativity: '0.98';
      Note: 'Soft alkali metal; loses 1 electron easily in battery cells (LiF, Li2O, Li2CO3).'),
    (Sym: 'C'; Name: 'Carbon'; Z: 6; Conf: '2, 4 (1s2 2s2 2p2)'; Val: 4; Grp: '14 (IVA)'; Per: '2';
      Radius: '67 pm'; Ionization: '1086 kJ/mol'; Electronegativity: '2.55';
      Note: 'Forms 4 covalent bonds; backbone of fuels (CH4) and circuit plastics.'),
    (Sym: 'N'; Name: 'Nitrogen'; Z: 7; Conf: '2, 5 (1s2 2s2 2p3)'; Val: 5; Grp: '15 (VA)'; Per: '2';
      Radius: '56 pm'; Ionization: '1402 kJ/mol'; Electronegativity: '3.04';
      Note: 'Shares 3 electrons to reach an octet; major component of air.'),
    (Sym: 'O'; Name: 'Oxygen'; Z: 8; Conf: '2, 6 (1s2 2s2 2p4)'; Val: 6; Grp: '16 (VIA)'; Per: '2';
      Radius: '48 pm'; Ionization: '1314 kJ/mol'; Electronegativity: '3.44';
      Note: 'Needs 2 electrons; forms ionic oxides (Li2O) and covalent water/silica (H2O, SiO2).'),
    (Sym: 'F'; Name: 'Fluorine'; Z: 9; Conf: '2, 7 (1s2 2s2 2p5)'; Val: 7; Grp: '17 (VIIA)'; Per: '2';
      Radius: '42 pm'; Ionization: '1681 kJ/mol'; Electronegativity: '3.98';
      Note: 'Highest electronegativity; pulls 1 electron from metals to form ionic fluorides (LiF).'),
    (Sym: 'Na'; Name: 'Sodium'; Z: 11; Conf: '2, 8, 1 ([Ne] 3s1)'; Val: 1; Grp: '1 (IA)'; Per: '3';
      Radius: '190 pm'; Ionization: '496 kJ/mol'; Electronegativity: '0.93';
      Note: 'Alkali metal; donates 1 valence electron to chlorine to make table salt (NaCl).'),
    (Sym: 'Mg'; Name: 'Magnesium'; Z: 12; Conf: '2, 8, 2 ([Ne] 3s2)'; Val: 2; Grp: '2 (IIA)'; Per: '3';
      Radius: '145 pm'; Ionization: '738 kJ/mol'; Electronegativity: '1.31';
      Note: 'Loses 2 valence electrons to form Mg2+ ions in alloys and antacids.'),
    (Sym: 'Si'; Name: 'Silicon'; Z: 14; Conf: '2, 8, 4 ([Ne] 3s2 3p2)'; Val: 4; Grp: '14 (IVA)'; Per: '3';
      Radius: '111 pm'; Ionization: '786 kJ/mol'; Electronegativity: '1.90';
      Note: 'Metalloid backbone of microchips and silica glass (SiO2).'),
    (Sym: 'P'; Name: 'Phosphorus'; Z: 15; Conf: '2, 8, 5 ([Ne] 3s2 3p3)'; Val: 5; Grp: '15 (VA)'; Per: '3';
      Radius: '98 pm'; Ionization: '1012 kJ/mol'; Electronegativity: '2.19';
      Note: 'Shares 3 electrons in covalent compounds; used in matchboxes and fertilizers.'),
    (Sym: 'S'; Name: 'Sulfur'; Z: 16; Conf: '2, 8, 6 ([Ne] 3s2 3p4)'; Val: 6; Grp: '16 (VIA)'; Per: '3';
      Radius: '88 pm'; Ionization: '1000 kJ/mol'; Electronegativity: '2.58';
      Note: 'Gains or shares 2 electrons; used in vulcanized rubber and batteries.'),
    (Sym: 'Cl'; Name: 'Chlorine'; Z: 17; Conf: '2, 8, 7 ([Ne] 3s2 3p5)'; Val: 7; Grp: '17 (VIIA)'; Per: '3';
      Radius: '79 pm'; Ionization: '1251 kJ/mol'; Electronegativity: '3.16';
      Note: 'Halogen with 7 valence electrons; gains 1 electron from Na to form table salt (NaCl).')
  );

  { Alphabetical by formula on purpose (never sorted by hazard). The notes only
    describe the structure and everyday product; whether a compound is a hazard is for the player to decide. }
  Compounds: array[0..7] of TComp = (
    (Formula: 'CH4'; Name: 'Methane'; Bond: 'covalent'; Product: 'Household cooking fuel / biogas'; ElA: 'C'; ElB: 'H';
      Note: 'Carbon shares 4 electron pairs with 4 hydrogen atoms to complete its octet.'),
    (Formula: 'CO2'; Name: 'Carbon dioxide'; Bond: 'covalent'; Product: 'Fire extinguisher & soda'; ElA: 'C'; ElB: 'O';
      Note: 'Linear covalent molecule; already oxidized carbon.'),
    (Formula: 'H2O'; Name: 'Water'; Bond: 'covalent'; Product: 'Drinking water & household tap water'; ElA: 'H'; ElB: 'O';
      Note: 'Oxygen shares 1 electron pair with each hydrogen atom, leaving 2 lone pairs on O.'),
    (Formula: 'Li2CO3'; Name: 'Lithium carbonate'; Bond: 'ionic'; Product: 'Lithium battery material'; ElA: 'Li'; ElB: 'O';
      Note: 'Ionic salt containing Li+ ions and carbonate (CO3^2-) ions.'),
    (Formula: 'Li2O'; Name: 'Lithium oxide'; Bond: 'ionic'; Product: 'Damaged lithium battery residue'; ElA: 'Li'; ElB: 'O';
      Note: 'Two Li atoms each transfer 1 electron to O (valence 6), forming 2[Li]+ and [:O:]2- ions.'),
    (Formula: 'LiF'; Name: 'Lithium fluoride'; Bond: 'ionic'; Product: 'Lithium battery electrolyte salt'; ElA: 'F'; ElB: 'Li';
      Note: 'Li transfers 1 electron to F, forming [Li]+ and [:F:]- ions.'),
    (Formula: 'NaCl'; Name: 'Sodium chloride'; Bond: 'ionic'; Product: 'Kitchen table salt'; ElA: 'Cl'; ElB: 'Na';
      Note: 'Na transfers 1 electron to Cl, forming [Na]+ and [:Cl:]- ions.'),
    (Formula: 'SiO2'; Name: 'Silicon dioxide'; Bond: 'covalent'; Product: 'Glass & microchips'; ElA: 'O'; ElB: 'Si';
      Note: 'Silicon shares 2 electron pairs (double bond) with each oxygen atom (O = Si = O).')
  );

function NormSym(const S: string; out Sym: string): Boolean;
var
  T: string;
  I: Integer;
begin
  Result := False;
  Sym := '';
  T := Trim(S);
  if (Length(T) < 1) or (Length(T) > 2) then
    Exit;
  for I := 1 to Length(T) do
    if not (T[I] in ['A'..'Z', 'a'..'z']) then
      Exit;
  Sym := UpCase(T[1]);
  if Length(T) = 2 then
    Sym := Sym + LowerCase(T[2]);
  Result := True;
end;

function FindElem(const Sym: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := Low(Elements) to High(Elements) do
    if Elements[I].Sym = Sym then
    begin
      Result := I;
      Exit;
    end;
end;

function PairKey(const A, B: string): string;
begin
  if A <= B then
    Result := A + '|' + B
  else
    Result := B + '|' + A;
end;

function ElemText(Index: Integer): string;
begin
  with Elements[Index] do
    Result := Name + ' (' + Sym + ')  -  1. Atomic Number: ' + IntToStr(Z) + LineEnding +
      '  2. Electron Configuration: ' + Conf + LineEnding +
      '  3. Valence Electrons: ' + IntToStr(Val) + LineEnding +
      '  4. Group: ' + Grp + LineEnding +
      '  5. Period: ' + Per + LineEnding +
      '  6. Periodic Properties: Radius ' + Radius + ' | Ionization ' + Ionization +
      ' | Electronegativity ' + Electronegativity + LineEnding +
      '  ' + Note + LineEnding;
end;

function CompoundList: string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(Compounds) to High(Compounds) do
  begin
    if Result <> '' then
      Result := Result + ', ';
    Result := Result + Compounds[I].Formula;
  end;
end;

function ElementList: string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(Elements) to High(Elements) do
  begin
    if Result <> '' then
      Result := Result + ', ';
    Result := Result + Elements[I].Sym;
  end;
end;

procedure ShowCompound(var Res: string; Index: Integer);
var
  Ia, Ib: Integer;
begin
  with Compounds[Index] do
  begin
    AddLine(Res, 'Compound : ' + Name);
    AddLine(Res, 'Formula  : ' + Formula);
    AddLine(Res, 'Bond type: ' + Bond);
    AddLine(Res, 'Product  : ' + Product);
    AddLine(Res, 'Note     : ' + Note);
    Ia := FindElem(ElA);
    Ib := FindElem(ElB);
  end;
  AddLine(Res, '');
  AddLine(Res, 'Element records:');
  if Ia >= 0 then AddLine(Res, ElemText(Ia));
  if Ib >= 0 then AddLine(Res, ElemText(Ib));
end;

function SolveC11(const V: array of string; out Res: string): Boolean;
var
  F, S1, S2, N1, N2, Key: string;
  I, E1: Integer;
begin
  Result := False;
  Res := '';
  F := UpperCase(Trim(V[2]));
  if F <> '' then
  begin
    for I := Low(Compounds) to High(Compounds) do
      if UpperCase(Compounds[I].Formula) = F then
      begin
        ShowCompound(Res, I);
        Result := True;
        Exit;
      end;
    Res := 'This formula is not one of the household compounds in the guidebook.' +
      LineEnding + 'Known formulas: ' + CompoundList;
    Exit;
  end;

  S1 := Trim(V[0]);
  S2 := Trim(V[1]);
  if (S1 = '') and (S2 <> '') then
  begin
    S1 := S2;
    S2 := '';
  end;
  if S1 = '' then
  begin
    Res := 'Input needed: type one element symbol, two element symbols, or a compound formula.' +
      LineEnding + 'Elements: ' + ElementList + LineEnding + 'Compounds (A-Z): ' + CompoundList;
    Exit;
  end;
  if not NormSym(S1, N1) then
  begin
    Res := '"' + S1 + '" is not an element symbol. Use one or two letters, for example Li or Na.';
    Exit;
  end;
  if S2 = '' then
  begin
    E1 := FindElem(N1);
    if E1 < 0 then
    begin
      Res := 'The element ' + N1 + ' is not in the guidebook table.' + LineEnding +
        'Elements: ' + ElementList;
      Exit;
    end;
    AddLine(Res, 'Element record:');
    AddLine(Res, ElemText(E1));
    Result := True;
    Exit;
  end;
  if not NormSym(S2, N2) then
  begin
    Res := '"' + S2 + '" is not an element symbol. Use one or two letters, for example Li or Na.';
    Exit;
  end;
  Key := PairKey(N1, N2);
  for I := Low(Compounds) to High(Compounds) do
    if PairKey(Compounds[I].ElA, Compounds[I].ElB) = Key then
    begin
      ShowCompound(Res, I);
      Result := True;
      Exit;
    end;
  Res := 'This pair is not one of the household compounds in the guidebook.' + LineEnding +
    'Compounds (A-Z): ' + CompoundList;
end;

{ ------------------------------------------------------------------ }
{ C12 - Unit and prefix helper                                        }
{ ------------------------------------------------------------------ }

type
  TUnitPair = record
    FromU, ToU: string;
    Factor: Double;
  end;

const
  UnitPairs: array[0..9] of TUnitPair = (
    (FromU: 'm'; ToU: 'cm'; Factor: 100),
    (FromU: 'm²'; ToU: 'cm²'; Factor: 10000),
    (FromU: 'Pa'; ToU: 'kPa'; Factor: 0.001),
    (FromU: 'N'; ToU: 'kN'; Factor: 0.001),
    (FromU: 's'; ToU: 'min'; Factor: 1 / 60),
    (FromU: 'min'; ToU: 'h'; Factor: 1 / 60),
    (FromU: 's'; ToU: 'h'; Factor: 1 / 3600),
    (FromU: 'm/s'; ToU: 'km/h'; Factor: 3.6),
    (FromU: 'Wh'; ToU: 'J'; Factor: 3600),
    (FromU: 'GB'; ToU: 'MB'; Factor: 1000)
  );

function SolveC12(const V: array of string; out Res: string): Boolean;
var
  X, Factor, Y: Double;
  Err, UFrom, UTo: string;
  I: Integer;
  Found: Boolean;
begin
  Result := False;
  Res := '';
  if not GetNum(V[0], 'Value', X, Err) then begin Res := Err; Exit; end;
  UFrom := V[1];
  UTo := V[2];
  Found := False;
  Factor := 1;
  if UFrom = UTo then
    Found := True
  else
    for I := Low(UnitPairs) to High(UnitPairs) do
    begin
      if (UnitPairs[I].FromU = UFrom) and (UnitPairs[I].ToU = UTo) then
      begin
        Factor := UnitPairs[I].Factor;
        Found := True;
        Break;
      end;
      if (UnitPairs[I].FromU = UTo) and (UnitPairs[I].ToU = UFrom) then
      begin
        Factor := 1 / UnitPairs[I].Factor;
        Found := True;
        Break;
      end;
    end;
  if not Found then
  begin
    Res := 'These two units measure different things, so they cannot be converted. ' +
      'Pick a matching pair, for example m and cm, or min and h.';
    Exit;
  end;
  Y := X * Factor;
  AddLine(Res, 'Factor : 1 ' + UFrom + ' = ' + FmtTrim(Factor, 6) + ' ' + UTo);
  AddLine(Res, 'Result : ' + FmtTrim(X, 6) + ' ' + UFrom + ' = ' + FmtTrim(Y, 6) + ' ' + UTo);
  Result := True;
end;

{ ------------------------------------------------------------------ }
{ Tool registry                                                       }
{ ------------------------------------------------------------------ }

function Fld(const ACaption, AUnit, AExample: string): TToolField;
begin
  Result.Caption := ACaption;
  Result.UnitText := AUnit;
  Result.Example := AExample;
  Result.Kind := fkEdit;
  Result.Items := '';
end;

function Cmb(const ACaption, AItems: string): TToolField;
begin
  Result.Caption := ACaption;
  Result.UnitText := '';
  Result.Example := '';
  Result.Kind := fkCombo;
  Result.Items := AItems;
end;

procedure AddTool(const AId, AName, AUsed, AFormula: string;
  const AFields: array of TToolField; ASolve: TSolveFunc);
var
  N, I: Integer;
begin
  N := Length(Tools);
  SetLength(Tools, N + 1);
  Tools[N].Id := AId;
  Tools[N].Name := AName;
  Tools[N].UsedIn := AUsed;
  Tools[N].Formula := AFormula;
  Tools[N].Solve := ASolve;
  SetLength(Tools[N].Fields, Length(AFields));
  for I := 0 to High(AFields) do
    Tools[N].Fields[I] := AFields[I];
end;

procedure BuildTools;
const
  BaseItems = '2 (binary)|10 (decimal)|16 (hex)';
  UnitItems = 'm|cm|m²|cm²|Pa|kPa|N|kN|s|min|h|m/s|km/h|Wh|J|GB|MB';
begin
  AddTool('C1', 'Battery Runtime & Discharge Optimizer',
    'Used in: Chapter 1, subchapter 1.6 (Battery and Maths); exam preparation in 1.7.',
    'Formulas: D = a + b·p²  (watts drawn)   R = E / D  (hours)   dR/dp = -2·b·E·p / D²' + LineEnding +
    'Question to answer: which power mode keeps a 90-minute exam alive without dropping ' +
    'below the performance the exam app needs? Enter your own numbers; the tool does not mark a mode as correct.',
    [Fld('Usable battery energy E', 'Wh', 'e.g. 24.0'),
     Fld('Fixed draw a (screen, RAM, disk)', 'W', 'e.g. 5.0'),
     Fld('Performance coefficient b', 'W (multiplies p²)', 'e.g. 34.0'),
     Fld('Performance fraction p', '0 to 1', 'e.g. 0.55'),
     Fld('Required exam runtime (optional)', 'min', 'e.g. 90'),
     Fld('Minimum performance (optional)', '0 to 1', 'e.g. 0.55')],
    @SolveC1);

  AddTool('C1b', 'Battery: Compare Modes',
    'Used in: Chapter 1, subchapter 1.6 (Battery and Maths) - compare several performance settings side by side.',
    'Type up to four performance values p (0 to 1). Each row shows D, R and a verdict, judged on its own: ' +
    'runtime is checked first, then performance. The helper does not mark a winner.',
    [Fld('Usable battery energy E', 'Wh', 'e.g. 24.0'),
     Fld('Fixed draw a', 'W', 'e.g. 5.0'),
     Fld('Performance coefficient b', 'W', 'e.g. 34.0'),
     Fld('Required exam runtime (optional)', 'min', 'e.g. 90'),
     Fld('Minimum performance (optional)', '0 to 1', 'e.g. 0.55'),
     Fld('Performance p, row 1', '0 to 1', 'e.g. 1.00'),
     Fld('Performance p, row 2', '0 to 1', 'e.g. 0.75'),
     Fld('Performance p, row 3', '0 to 1', 'e.g. 0.55'),
     Fld('Performance p, row 4', '0 to 1', 'e.g. 0.30')],
    @SolveC1Compare);

  AddTool('C2', 'Percentage Loss Over Time',
    'Used in: Chapter 1, subchapter 1.7 (Digital Exam), the battery question.',
    'Formulas: intervals = total / interval   total loss = loss × (total / interval)   ' +
    'remaining = start charge - total loss',
    [Fld('Loss per interval', '% per interval', 'e.g. 2'),
     Fld('Interval length', 'min', 'e.g. 15'),
     Fld('Total time', 'min', 'e.g. 45'),
     Fld('Start charge (optional)', '%', 'e.g. 100')],
    @SolveC2);

  AddTool('C3', 'Storage Capacity Check',
    'Used in: Chapter 1, subchapter 1.6 (Storage tab) and 1.7 (Digital Exam).',
    'Formulas: free = capacity - used   fits = free ≥ required.   Decimal GB, as printed in the game.',
    [Fld('Capacity', 'GB', 'e.g. 64'),
     Fld('Used space', 'GB', 'e.g. 23'),
     Fld('Required free space (optional)', 'GB', 'e.g. 10')],
    @SolveC3);

  AddTool('C4', 'Triangle Solver (Cosines + Sines)',
    'Used in: Chapter 2, subchapter 2.5 (Fastest Route Home: Church (A), School Gate (B), Home (C)).',
    'Law of Cosines: BC = √(AB² + AC² - 2 × AB × AC × cos(A))     Law of Sines: sin(B) / AC = sin(A) / BC' + LineEnding +
    'Mode A needs AB, AC and Angle A between them. Mode B needs AB, AC and BC. ' +
    'Fields that your mode does not use are ignored.',
    [Cmb('Mode', 'A: two sides + Angle A|B: three sides'),
     Fld('Side AB', 'm', 'e.g. 5.0'),
     Fld('Side AC', 'm', 'e.g. 7.0'),
     Fld('Angle A (Mode A)', 'degrees', 'e.g. 60'),
     Fld('Side BC (Mode B only)', 'm', 'e.g. 6.24')],
    @SolveC4);

  AddTool('C5', '3D Slant, Floor and Manhattan Distance',
    'General 3D geometry helper (straight-line, floor plan, and grid distance).',
    'Formulas: slant = √(dx² + dy² + dz²)   floor = √(dx² + dz²)   Manhattan = |dx| + |dy| + |dz|',
    [Fld('dx (floor plan)', 'm', 'e.g. 2.0'),
     Fld('dy (height difference)', 'm', 'e.g. 1.5'),
     Fld('dz (floor plan)', 'm', 'e.g. 5.5')],
    @SolveC5);

  AddTool('C6', 'Hydraulic Press (Pascal''s Law)',
    'Used in: Chapter 2, subchapters 2.6 and 2.7 (Pascal''s Law - Hydraulic Lift).',
    'Formulas: A = π(d/2)²   ratio = A2/A1 = (d2/d1)²   P = F1/A1   F2 = P × A2 = F1 × ratio   s2 = s1 × A1/A2',
    [Fld('Narrow plunger diameter d1', 'm', 'e.g. 0.10'),
     Fld('Wide plunger diameter d2', 'm', 'e.g. 0.25'),
     Fld('Push force F1', 'N', 'e.g. 20'),
     Fld('Narrow stroke s1 (optional)', 'm', 'e.g. 0.05')],
    @SolveC6);

  AddTool('C7', 'GLB / GLBB Braking Distance',
    'Used in: Chapter 3, subchapters 3.1, 3.4, 3.5 and 3.6 (Bike ride GLBB demo).',
    'Formulas: s = s0 + v0·t + ½·a·t²   braking s = v0² / (2a)   t = v0 / a   v(t) = v0 - a·t' + LineEnding +
    'GLB = constant speed while coasting. GLBB = speed rises while pedalling or falls steadily while braking.',
    [Fld('Cruise speed v0', 'm/s', 'e.g. 10'),
     Fld('Braking deceleration a (size)', 'm/s²', 'e.g. 2.5'),
     Fld('Route length (optional)', 'm', 'e.g. 109'),
     Fld('Reaction time (optional)', 's', 'e.g. 0')],
    @SolveC7);

  AddTool('C8', 'Belt Speed and Position Graph',
    'Used in: Chapter 3, subchapter 3.6 (conveyor belt graph panel).',
    'Accelerating (t ≤ t_accel): v = v0 + a·t, s = v0·t + ½·a·t².  Then it cruises at v0 + a·t_accel.' + LineEnding +
    'Enter a query time t, a belt length L, or both.',
    [Fld('Start speed v0', 'm/s', 'e.g. 1.0'),
     Fld('Acceleration a', 'm/s²', 'e.g. 0.5'),
     Fld('Acceleration time t_accel', 's', 'e.g. 3.0'),
     Fld('Query time t (optional)', 's', 'e.g. 2.0'),
     Fld('Belt length L (optional)', 'm', 'e.g. 10')],
    @SolveC8);

  AddTool('C9', 'Quadratic Solver + Rectangle Model',
    'Used in: Chapter 3, subchapter 3.4 (Entrance ticket).',
    'Formula: x = (-b ± √(b² - 4ac)) / 2a.   Rectangle model: x·(x - d) = A, i.e. x² - d·x - A = 0.' + LineEnding +
    'Roots are printed as an ordered pair, larger first. Fields your mode does not use are ignored.',
    [Cmb('Mode', 'Coefficients a, b, c|Rectangle: area and difference'),
     Fld('a (Coefficients mode)', '', 'e.g. 1'),
     Fld('b (Coefficients mode)', '', 'e.g. -5'),
     Fld('c (Coefficients mode)', '', 'e.g. 6'),
     Fld('Area A (Rectangle mode)', 'square units', 'e.g. 15'),
     Fld('Length minus width d', 'units', 'e.g. 2')],
    @SolveC9);

  AddTool('C10a', 'Base Converter (bin / dec / hex)',
    'Used in: Chapter 3, subchapter 3.7 (Manual recovery).',
    'Digits: 0123456789ABCDEF. Binary allows 0-1, decimal 0-9, hex 0-9 and A-F. No 0b / 0x prefix, no negatives.' + LineEnding +
    'Division ladder: divide by the target base again and again; the remainders, read bottom to top, are the digits.',
    [Fld('Value', 'digits only', 'e.g. 2D'),
     Cmb('From base', BaseItems),
     Cmb('To base', BaseItems),
     Cmb('Show division ladder', 'Yes|No')],
    @SolveC10Convert);

  AddTool('C10b', 'Binary Arithmetic (add / subtract)',
    'Used in: Chapter 3, subchapter 3.7 (Manual recovery).',
    'Column addition with carry, column subtraction with borrow. Both operands are binary (digits 0 and 1). ' +
    'The result must not be negative.',
    [Fld('Operand A (binary)', '0 and 1 only', 'e.g. 101101'),
     Cmb('Operator', '+ (add)|- (subtract)'),
     Fld('Operand B (binary)', '0 and 1 only', 'e.g. 1011')],
    @SolveC10Arith);

  AddTool('C11', 'Element & Compound Reference',
    'Used in: Chapter 3, subchapter 3.3 (Household Chemistry).',
    'A lookup table, not a solver. Type one or two element symbols (for example Li and O), or a formula such as Li2O. ' +
    'Compounds are listed A-Z. The reference describes structure; deciding what is a household hazard is your job.',
    [Fld('Element symbol 1', 'e.g. Li', 'Li'),
     Fld('Element symbol 2 (optional)', 'e.g. O', 'O'),
     Fld('Or compound formula', 'e.g. NaCl', 'NaCl')],
    @SolveC11);

  AddTool('C12', 'Unit and Prefix Helper',
    'Used in: any chapter - prevents mixing cm with m or minutes with hours.',
    'Factors: m→cm ×100, m²→cm² ×10 000, Pa→kPa ÷1000, N→kN ÷1000, s→min ÷60, min→h ÷60, ' +
    'm/s→km/h ×3.6, Wh→J ×3600, GB→MB ×1000 (decimal). Reverse directions work too.',
    [Fld('Value', 'number', 'e.g. 45'),
     Cmb('From unit', UnitItems),
     Cmb('To unit', UnitItems)],
    @SolveC12);
end;

function ToolCount: Integer;
begin
  Result := Length(Tools);
end;

function GetTool(Index: Integer): TToolDef;
begin
  Result := Tools[Index];
end;

initialization
  BuildTools;

end.
