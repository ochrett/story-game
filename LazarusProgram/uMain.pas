unit uMain;

{ RUANG 10 companion - main window.
  All controls are created in code (see FormCreate) so the .lfm only has to
  describe the empty form. Tabs: STEM Calculator, Chapter 1, Chapter 2, Chapter 3.
  This program is standalone: it does not talk to the Godot game. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, ExtCtrls, ComCtrls,
  uCalcLogic, uGuideData;

type
  { Everything the form needs to know about one calculator tool page. }
  TToolView = class
  public
    Tool: TToolDef;
    Panel: TPanel;
    Inputs: array of TControl;   // TEdit or TComboBox, same order as Tool.Fields
    StatusLbl: TLabel;
    OutMemo: TMemo;
  end;

  TMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FPages: TPageControl;
    FToolList: TListBox;
    FToolHost: TPanel;
    FViews: TList;
    FChapList: array[1..3] of TListBox;
    FChapHeader: array[1..3] of TLabel;
    FChapHappens: array[1..3] of TMemo;
    FChapToDo: array[1..3] of TMemo;
    FChapTip: array[1..3] of TMemo;
    procedure BuildCalculatorTab;
    procedure BuildToolView(Index: Integer);
    procedure BuildChapterTab(Ch: Integer);
    procedure ToolSelect(Sender: TObject);
    procedure CalcClick(Sender: TObject);
    procedure ClearClick(Sender: TObject);
    procedure EditKeyPress(Sender: TObject; var Key: Char);
    procedure ChapterSelect(Sender: TObject);
    procedure RunTool(Index: Integer);
  public
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

const
  // TColor is $00BBGGRR
  ColCream = TColor($00E8F4FA);   // warm cream background
  ColPanel = TColor($00F2F8FC);   // lighter cream for info boxes
  ColMemo = TColor($00F8FDFF);    // near-white for text areas
  ColInk = TColor($001E283C);     // dark brown text
  ColSoft = TColor($00506478);    // softer brown for unit hints
  ColErr = TColor($001E1EA0);     // dark red
  ColOk = TColor($00326E1E);      // dark green

  StatusHint = 'Fill in the fields, then press Calculate (or press Enter in a field).';

procedure StyleMemo(M: TMemo; ReadOnlyText: Boolean);
begin
  M.ReadOnly := ReadOnlyText;
  M.ScrollBars := ssAutoVertical;
  M.WordWrap := True;
  M.Color := ColMemo;
  M.Font.Color := ColInk;
end;

{ ------------------------------------------------------------------ }
{ Form                                                                }
{ ------------------------------------------------------------------ }

procedure TMainForm.FormCreate(Sender: TObject);
var
  Ch: Integer;
begin
  Caption := 'RUANG 10 - Guidebook and STEM Calculator';
  Color := ColCream;
  Font.Size := 10;
  Font.Color := ColInk;
  Constraints.MinWidth := 1100;
  Constraints.MinHeight := 680;
  Position := poScreenCenter;

  FViews := TList.Create;
  FPages := TPageControl.Create(Self);
  FPages.Parent := Self;
  FPages.Align := alClient;

  BuildCalculatorTab;
  for Ch := 1 to ChapterCount do
    BuildChapterTab(Ch);
end;

destructor TMainForm.Destroy;
var
  I: Integer;
begin
  if FViews <> nil then
  begin
    for I := 0 to FViews.Count - 1 do
      TToolView(FViews[I]).Free;
    FViews.Free;
    FViews := nil;
  end;
  inherited Destroy;
end;

{ ------------------------------------------------------------------ }
{ Tab 1 - STEM Calculator                                             }
{ ------------------------------------------------------------------ }

procedure TMainForm.BuildCalculatorTab;
var
  Sheet: TTabSheet;
  Root, LeftPnl: TPanel;
  Hdr: TLabel;
  I: Integer;
  T: TToolDef;
begin
  Sheet := TTabSheet.Create(FPages);
  Sheet.PageControl := FPages;
  Sheet.Caption := 'STEM Calculator';

  Root := TPanel.Create(Self);
  Root.Parent := Sheet;
  Root.Align := alClient;
  Root.BevelOuter := bvNone;
  Root.Color := ColCream;

  LeftPnl := TPanel.Create(Self);
  LeftPnl.Parent := Root;
  LeftPnl.Align := alLeft;
  LeftPnl.Width := 340;
  LeftPnl.BevelOuter := bvNone;
  LeftPnl.Color := ColCream;

  Hdr := TLabel.Create(Self);
  Hdr.Parent := LeftPnl;
  Hdr.Align := alTop;
  Hdr.Caption := 'Choose a tool:';
  Hdr.Font.Style := [fsBold];
  Hdr.Font.Color := ColInk;
  Hdr.BorderSpacing.Around := 8;

  FToolList := TListBox.Create(Self);
  FToolList.Parent := LeftPnl;
  FToolList.Align := alClient;
  FToolList.BorderSpacing.Around := 8;
  FToolList.Color := ColMemo;
  FToolList.Font.Color := ColInk;
  FToolList.OnClick := @ToolSelect;

  FToolHost := TPanel.Create(Self);
  FToolHost.Parent := Root;
  FToolHost.Align := alClient;
  FToolHost.BevelOuter := bvNone;
  FToolHost.Color := ColCream;

  for I := 0 to ToolCount - 1 do
  begin
    T := GetTool(I);
    FToolList.Items.Add(T.Id + '  ' + T.Name);
    BuildToolView(I);
  end;
  if FToolList.Items.Count > 0 then
  begin
    FToolList.ItemIndex := 0;
    ToolSelect(FToolList);
  end;
end;

procedure TMainForm.BuildToolView(Index: Integer);
var
  V: TToolView;
  T: TToolDef;
  Pnl, HeadPnl, ColPnl: TPanel;
  TitleLbl, Lbl, UnitLbl: TLabel;
  InfoMemo: TMemo;
  Ed: TEdit;
  Cb: TComboBox;
  BtnCalc, BtnClear: TButton;
  I, Y: Integer;
begin
  T := GetTool(Index);
  V := TToolView.Create;
  V.Tool := T;
  FViews.Add(V);

  Pnl := TPanel.Create(Self);
  Pnl.Parent := FToolHost;
  Pnl.Align := alClient;
  Pnl.BevelOuter := bvNone;
  Pnl.Color := ColCream;
  Pnl.Visible := False;
  V.Panel := Pnl;

  HeadPnl := TPanel.Create(Self);
  HeadPnl.Parent := Pnl;
  HeadPnl.Align := alTop;
  HeadPnl.Top := 0;
  HeadPnl.Height := 40;
  HeadPnl.BevelOuter := bvNone;
  HeadPnl.Color := ColCream;

  TitleLbl := TLabel.Create(Self);
  TitleLbl.Parent := HeadPnl;
  TitleLbl.Left := 12;
  TitleLbl.Top := 8;
  TitleLbl.Caption := T.Id + ' - ' + T.Name;
  TitleLbl.Font.Size := 14;
  TitleLbl.Font.Style := [fsBold];
  TitleLbl.Font.Color := ColInk;

  InfoMemo := TMemo.Create(Self);
  InfoMemo.Parent := Pnl;
  InfoMemo.Align := alTop;
  InfoMemo.Top := 40;
  InfoMemo.Height := 100;
  InfoMemo.BorderSpacing.Left := 12;
  InfoMemo.BorderSpacing.Right := 12;
  InfoMemo.BorderSpacing.Bottom := 6;
  StyleMemo(InfoMemo, True);
  InfoMemo.Color := ColPanel;
  InfoMemo.Lines.Text := T.UsedIn + LineEnding + LineEnding + T.Formula;

  ColPnl := TPanel.Create(Self);
  ColPnl.Parent := Pnl;
  ColPnl.Align := alLeft;
  ColPnl.Width := 490;
  ColPnl.BevelOuter := bvNone;
  ColPnl.Color := ColCream;

  SetLength(V.Inputs, Length(T.Fields));
  Y := 10;
  for I := 0 to High(T.Fields) do
  begin
    Lbl := TLabel.Create(Self);
    Lbl.Parent := ColPnl;
    Lbl.AutoSize := False;
    Lbl.WordWrap := True;
    Lbl.Layout := tlCenter;
    Lbl.SetBounds(12, Y - 4, 190, 32);
    Lbl.Caption := T.Fields[I].Caption;
    Lbl.Font.Color := ColInk;

    if T.Fields[I].Kind = fkCombo then
    begin
      Cb := TComboBox.Create(Self);
      Cb.Parent := ColPnl;
      Cb.Style := csDropDownList;
      Cb.SetBounds(208, Y, 270, 26);
      Cb.Items.Text := StringReplace(T.Fields[I].Items, '|', LineEnding, [rfReplaceAll]);
      Cb.ItemIndex := 0;
      V.Inputs[I] := Cb;
    end
    else
    begin
      Ed := TEdit.Create(Self);
      Ed.Parent := ColPnl;
      Ed.SetBounds(208, Y, 100, 26);
      Ed.TextHint := T.Fields[I].Example;
      Ed.Tag := Index;
      Ed.OnKeyPress := @EditKeyPress;
      V.Inputs[I] := Ed;

      UnitLbl := TLabel.Create(Self);
      UnitLbl.Parent := ColPnl;
      UnitLbl.AutoSize := False;
      UnitLbl.WordWrap := True;
      UnitLbl.Layout := tlCenter;
      UnitLbl.SetBounds(316, Y - 4, 165, 32);
      UnitLbl.Caption := T.Fields[I].UnitText;
      UnitLbl.Font.Color := ColSoft;
    end;
    Inc(Y, 38);
  end;

  BtnCalc := TButton.Create(Self);
  BtnCalc.Parent := ColPnl;
  BtnCalc.SetBounds(12, Y + 6, 130, 34);
  BtnCalc.Caption := 'Calculate';
  BtnCalc.Tag := Index;
  BtnCalc.OnClick := @CalcClick;

  BtnClear := TButton.Create(Self);
  BtnClear.Parent := ColPnl;
  BtnClear.SetBounds(152, Y + 6, 110, 34);
  BtnClear.Caption := 'Clear';
  BtnClear.Tag := Index;
  BtnClear.OnClick := @ClearClick;

  V.StatusLbl := TLabel.Create(Self);
  V.StatusLbl.Parent := ColPnl;
  V.StatusLbl.AutoSize := False;
  V.StatusLbl.WordWrap := True;
  V.StatusLbl.SetBounds(12, Y + 50, 466, 40);
  V.StatusLbl.Caption := StatusHint;
  V.StatusLbl.Font.Color := ColSoft;

  V.OutMemo := TMemo.Create(Self);
  V.OutMemo.Parent := Pnl;
  V.OutMemo.Align := alClient;
  V.OutMemo.BorderSpacing.Around := 8;
  StyleMemo(V.OutMemo, True);
  V.OutMemo.Font.Name := 'Courier New';
  V.OutMemo.Font.Size := 10;
  V.OutMemo.Lines.Text := 'Results appear here.';
end;

procedure TMainForm.ToolSelect(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to FViews.Count - 1 do
    TToolView(FViews[I]).Panel.Visible := (I = FToolList.ItemIndex);
end;

procedure TMainForm.RunTool(Index: Integer);
var
  V: TToolView;
  Vals: array of string;
  I: Integer;
  Res: string;
  Ok: Boolean;
begin
  if (Index < 0) or (Index >= FViews.Count) then
    Exit;
  V := TToolView(FViews[Index]);
  SetLength(Vals, Length(V.Inputs));
  for I := 0 to High(V.Inputs) do
    if V.Inputs[I] is TComboBox then
      Vals[I] := TComboBox(V.Inputs[I]).Text
    else
      Vals[I] := TEdit(V.Inputs[I]).Text;
  Res := '';
  try
    Ok := V.Tool.Solve(Vals, Res);
  except
    Ok := False;
    Res := 'These numbers could not be calculated (for example a value that is far too ' +
      'large or small). Please check your inputs and try again.';
  end;
  V.OutMemo.Lines.Text := Res;
  if Ok then
  begin
    V.StatusLbl.Font.Color := ColOk;
    V.StatusLbl.Caption := 'Result ready.';
  end
  else
  begin
    V.StatusLbl.Font.Color := ColErr;
    V.StatusLbl.Caption := 'Please check your input - see the message on the right.';
  end;
end;

procedure TMainForm.CalcClick(Sender: TObject);
begin
  RunTool(TComponent(Sender).Tag);
end;

procedure TMainForm.EditKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    RunTool(TComponent(Sender).Tag);
  end;
end;

procedure TMainForm.ClearClick(Sender: TObject);
var
  V: TToolView;
  I: Integer;
begin
  I := TComponent(Sender).Tag;
  if (I < 0) or (I >= FViews.Count) then
    Exit;
  V := TToolView(FViews[I]);
  for I := 0 to High(V.Inputs) do
    if V.Inputs[I] is TComboBox then
      TComboBox(V.Inputs[I]).ItemIndex := 0
    else
      TEdit(V.Inputs[I]).Text := '';
  V.OutMemo.Lines.Text := 'Results appear here.';
  V.StatusLbl.Font.Color := ColSoft;
  V.StatusLbl.Caption := StatusHint;
end;

{ ------------------------------------------------------------------ }
{ Tabs 2-4 - Chapter guidebooks                                       }
{ ------------------------------------------------------------------ }

procedure TMainForm.BuildChapterTab(Ch: Integer);
var
  Sheet: TTabSheet;
  Root, Body, RightPnl: TPanel;
  OvBox, ListBox, GbHappens, GbToDo, GbTip: TGroupBox;
  OvMemo: TMemo;
  Spl: TSplitter;
  I: Integer;
  S: TSubChapter;

  function MakeMemo(AParent: TWinControl): TMemo;
  begin
    Result := TMemo.Create(Self);
    Result.Parent := AParent;
    Result.Align := alClient;
    Result.BorderSpacing.Around := 4;
    StyleMemo(Result, True);
  end;

begin
  Sheet := TTabSheet.Create(FPages);
  Sheet.PageControl := FPages;
  Sheet.Caption := 'Chapter ' + IntToStr(Ch);

  Root := TPanel.Create(Self);
  Root.Parent := Sheet;
  Root.Align := alClient;
  Root.BevelOuter := bvNone;
  Root.Color := ColCream;

  { Top panel: chapter overview }
  OvBox := TGroupBox.Create(Self);
  OvBox.Parent := Root;
  OvBox.Align := alTop;
  OvBox.Top := 0;
  OvBox.Height := 210;
  OvBox.BorderSpacing.Around := 6;
  OvBox.Caption := 'Chapter Overview - ' + ChapterTitle(Ch);
  OvMemo := MakeMemo(OvBox);
  OvMemo.Lines.Text := ChapterOverview(Ch);

  Spl := TSplitter.Create(Self);
  Spl.Parent := Root;
  Spl.Align := alTop;
  Spl.Top := 230;
  Spl.Height := 6;

  Body := TPanel.Create(Self);
  Body.Parent := Root;
  Body.Align := alClient;
  Body.BevelOuter := bvNone;
  Body.Color := ColCream;

  { Left: subchapter navigator }
  ListBox := TGroupBox.Create(Self);
  ListBox.Parent := Body;
  ListBox.Align := alLeft;
  ListBox.Width := 330;
  ListBox.BorderSpacing.Around := 6;
  ListBox.Caption := 'Subchapters (click one)';

  FChapList[Ch] := TListBox.Create(Self);
  FChapList[Ch].Parent := ListBox;
  FChapList[Ch].Align := alClient;
  FChapList[Ch].BorderSpacing.Around := 4;
  FChapList[Ch].Color := ColMemo;
  FChapList[Ch].Font.Color := ColInk;
  FChapList[Ch].Tag := Ch;
  FChapList[Ch].OnClick := @ChapterSelect;
  for I := 0 to SubCount(Ch) - 1 do
  begin
    S := GetSub(Ch, I);
    FChapList[Ch].Items.Add(S.Beat + '  ' + S.Short);
  end;

  { Right: details }
  RightPnl := TPanel.Create(Self);
  RightPnl.Parent := Body;
  RightPnl.Align := alClient;
  RightPnl.BevelOuter := bvNone;
  RightPnl.Color := ColCream;

  FChapHeader[Ch] := TLabel.Create(Self);
  FChapHeader[Ch].Parent := RightPnl;
  FChapHeader[Ch].Align := alTop;
  FChapHeader[Ch].Top := 0;
  FChapHeader[Ch].AutoSize := False;
  FChapHeader[Ch].Height := 32;
  FChapHeader[Ch].Layout := tlCenter;
  FChapHeader[Ch].Font.Size := 12;
  FChapHeader[Ch].Font.Style := [fsBold];
  FChapHeader[Ch].Font.Color := ColInk;
  FChapHeader[Ch].BorderSpacing.Left := 6;

  GbHappens := TGroupBox.Create(Self);
  GbHappens.Parent := RightPnl;
  GbHappens.Align := alTop;
  GbHappens.Top := 32;
  GbHappens.Height := 130;
  GbHappens.BorderSpacing.Around := 6;
  GbHappens.Caption := 'What Happens';
  FChapHappens[Ch] := MakeMemo(GbHappens);

  GbTip := TGroupBox.Create(Self);
  GbTip.Parent := RightPnl;
  GbTip.Align := alBottom;
  GbTip.Height := 120;
  GbTip.BorderSpacing.Around := 6;
  GbTip.Caption := 'Mini-Game / Calculator Tip';
  FChapTip[Ch] := MakeMemo(GbTip);

  GbToDo := TGroupBox.Create(Self);
  GbToDo.Parent := RightPnl;
  GbToDo.Align := alClient;
  GbToDo.BorderSpacing.Around := 6;
  GbToDo.Caption := 'What You Need to Do';
  FChapToDo[Ch] := MakeMemo(GbToDo);

  if FChapList[Ch].Items.Count > 0 then
  begin
    FChapList[Ch].ItemIndex := 0;
    ChapterSelect(FChapList[Ch]);
  end;
end;

procedure TMainForm.ChapterSelect(Sender: TObject);
var
  Ch, I: Integer;
  S: TSubChapter;
begin
  Ch := TComponent(Sender).Tag;
  if (Ch < 1) or (Ch > 3) then
    Exit;
  I := FChapList[Ch].ItemIndex;
  if (I < 0) or (I >= SubCount(Ch)) then
    Exit;
  S := GetSub(Ch, I);
  FChapHeader[Ch].Caption := S.Beat + ' - ' + S.Heading;
  FChapHappens[Ch].Lines.Text := S.Happens;
  FChapToDo[Ch].Lines.Text := S.ToDo;
  FChapTip[Ch].Lines.Text := S.Tip;
end;

end.
